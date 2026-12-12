# Ревью: `LocalStorage` + `LocalStorageError` (2026-12-12)

Контекст: `lib/src/shared/datasources/local_storage.dart`, `lib/src/utils/exceptions/local_storage_error.dart`  
Предыдущие: `2026-12-11-local-storage.md`, `2026-12-11-local-storage-rereview.md`

## Итог

Контракт зрелый: `TaskEither<Failure, …>`, `Option` для отсутствующего ключа, единый `_clearThenLeft` (best-effort clear), безопасный `Map<String, dynamic>.from`, актуальные dartdoc у error-типа. Главный блокер сейчас — **рассинхрон после удаления `keyNotFound`**. Остальное — диагностика и мелочи.

---

## Прогресс с прошлого rereview

| Пункт | Статус |
| --- | --- |
| Вложенный Do / дублирование clear | **fixed** — `_clearThenLeft` + `orElse` |
| Clear перекрывает исходный Failure | **fixed** — best-effort, наружу всегда original |
| Небезопасный `as Map<String, dynamic>` | **fixed** — `Map<String, dynamic>.from` |
| Комментарии про слой | **fixed** — class-doc про внутренний тип data-слоя |
| `keyNotFound` мёртв | **частично** — factory убран, но switch / freezed не дочищены |

---

## [high] Рассинхрон `keyNotFound`: source vs `toFailure` vs freezed

- Где:
  - `local_storage_error.dart` — factory `keyNotFound` **нет**
  - `toFailure()` — всё ещё `_KeyNotFound() => Failure.notFound()`
  - `local_storage_error.freezed.dart` — класс `_KeyNotFound` и ветки `map`/`when` **ещё есть**
- Что: публичный API варианта удалён, маппинг и codegen остались от старой модели
- Почему: после `build_runner` `_KeyNotFound` исчезнет → compile error в `toFailure`; до regen — мёртвая ветка и ложное ощущение, что вариант жив
- Рекомендация:
  1. убрать `_KeyNotFound()` из `switch` в `toFailure()`;
  2. прогнать `dart run build_runner build -d`;
  3. поправить dartdoc `toFailure` (уже не упоминать notFound, если его нет)
- Статус: open

## [medium] `StackTrace` не передаётся в logger

- Где: все `(e, st)` в `tryCatch` (`save`, `getString`, `jsonDecode`, `Map.from`, `remove`)
- Что: `logger.e(..., error: e)` без `stackTrace: st`
- Статус: open

## [medium] У `convert` нет лога

- Где: `fromJson` → `(e, st) => LocalStorageError.convert(...).toFailure()`
- Что: decode / invalidType / cast логируются; convert — нет
- Рекомендация: тот же `logger.e(..., error: e, stackTrace: st)`
- Статус: open

## [low] Двойной лог при сбое clear

- Где: `_clearCorrupt` пишет `ошибка очистки`; `_clearThenLeft` при `Left` пишет ещё `не удалось очистить повреждённый ключ`
- Почему: шум; достаточно одного места (предпочтительно в `_clearThenLeft` с original + clearFailure, либо только в `_clearCorrupt`)
- Статус: open

## [low] Shadowing type parameter в `_clearThenLeft<T>`

- Где: `TaskEither<Failure, T> _clearThenLeft<T>(Failure failure)` внутри `LocalStorage<T>`
- Что: методный `T` затеняет generic класса
- Рекомендация: `_clearThenLeft<R>(Failure failure)` / `<A>`
- Статус: open

## [low] `var result` лишний

- Где: `load()` — можно `return TaskEither.Do(...)` и `final`, без промежуточной переменной
- Статус: open

## [low] Нет публичного `clear`

- Где: API — только `_clearCorrupt` / `_clearThenLeft`
- Почему: logout / reset onboarding обычно нужен явный reset ключа
- Статус: open

## [info] `shared/datasources/` вне `directory-structure.mdc`

- Статус: open (документация каталогов)

## [info] Лог при `Map.from` без `error`/`stackTrace`

- Где: ветка cast — сообщение есть, `e`/`st` в logger не передаются
- Статус: open

---

## Что ок

- Публичный API: `save` → `TaskEither<Failure, Unit>`, `load` → `TaskEither<Failure, Option<T>>`
- Нет ключа → `Right(none())`, не ошибка
- Corruption → единый `_clearThenLeft`, clear не подменяет исходный `Failure`
- `Map<String, dynamic>.from` вместо голого `as`
- Dartdoc класса и error-типа согласованы с фактическим слоем (маппинг в `LocalStorage`)
- `save` — один `tryCatch` без лишнего Do

## Декомпозиция

Не нужна. После починки `keyNotFound`/codegen достаточно точечных правок логов и имени generic у `_clearThenLeft`.
