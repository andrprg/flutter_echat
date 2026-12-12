# Повторное ревью: `LocalStorage` + `LocalStorageError`

Дата: 2026-12-11 (rereview)  
Контекст: `lib/src/shared/datasources/local_storage.dart`, `lib/src/utils/exceptions/local_storage_error.dart`  
Предыдущее: `codereview/2026-12-11-local-storage.md`

## Итог

Контракт заметно лучше: единый `TaskEither`, `Option` для «нет ключа», `toFailure()` на границе, clear через `await $` / `orElse`. Критичные пункты прошлого ревью закрыты. Остались стиль fpdart (вложенный Do), дублирование recovery и мелкие несогласованности.

---

## Закрыто с прошлого ревью

| Было | Статус |
| --- | --- |
| `load()` → `T?`, проглатывание ошибок | **fixed** → `TaskEither<Failure, Option<T>>` |
| Асимметрия save/load | **fixed** → оба `TaskEither<Failure, …>` |
| Fire-and-forget `_clearCorrupt().run()` | **fixed** → `await $(_clearCorrupt())` / `orElse` |
| `keyNotFound` как ошибка cache | **fixed** → `Right(none())` |
| Clear только при `invalidType` | **fixed** → также decode / convert через `orElse` |
| Двойной лог в финальном `match` | **fixed** (match убран) |

---

## [medium] Вложенный `TaskEither.Do` внутри `orElse`

- Где: `load()`, ветки `jsonDecode` и `fromJson` (`.orElse((failure) => TaskEither.Do(...))`)
- Что: Do внутри Do — против правила fpdart («не вкладывать один Do в другой»)
- Почему: сложнее читать; `$` внутреннего Do легко перепутать с внешним
- Рекомендация: вынести без вложенного Do, например:

```dart
TaskEither<Failure, Never> _clearThenLeft(Failure failure) =>
    _clearCorrupt().andThen(() => TaskEither.left(failure));
// или .flatMap((_) => TaskEither.left(failure))
```

и `.orElse(_clearThenLeft)` / `await $(_clearThenLeft(failure))` в ветке `invalidType`
- Статус: open

## [medium] Дублирование политики «corrupt → clear → Left»

- Где: три места — `orElse` у decode, ручной clear у `invalidType`, `orElse` у convert
- Что: одна семантика тремя копиями (и разным стилем)
- Почему: при смене политики (логировать? сохранять исходный Failure?) легко разъехаться
- Рекомендация: один хелпер `_clearThenLeft` + единый вызов
- Статус: open

## [medium] При ошибке clear теряется исходный Failure

- Где: `await $(_clearCorrupt())` внутри recovery
- Что: если `remove` упал → наружу уходит `Failure` от IO clear, а не `decode` / `invalidType` / `convert`
- Почему: вызывающий не узнает, *почему* данные были битыми; только что clear не удался
- Рекомендация (на выбор):
  - оставить как есть (fail-fast на IO) + задокументировать;
  - или clear best-effort: `await _clearCorrupt().run()` / `ignore`, затем всегда `Left(original)`;
  - или агрегировать оба в лог, наружу — original
- Статус: open

## [medium] `StackTrace` по-прежнему не в logger

- Где: все `(e, st) => …`
- Что: `st` не передаётся (`stackTrace: st`)
- Статус: open

## [medium] Небезопасный каст `Map`

- Где: `fromJson(decoded as Map<String, dynamic>)` после `decoded is! Map`
- Что: любой `Map` проходит проверку; `as Map<String, dynamic>` может бросить → уйдёт в `convert`
- Рекомендация: `Map<String, dynamic>.from(decoded as Map)` или проверка/`cast`
- Статус: open

## [low] `keyNotFound` мёртв для `LocalStorage`

- Где: `LocalStorageError.keyNotFound` + ветка в `toFailure()`
- Что: `load` больше не создаёт этот вариант (`none()` вместо Left)
- Почему: мёртвый API или запас под других потребителей — сейчас неочевидно
- Рекомендация: удалить вариант **или** явно оставить в dartdoc («для feature DataSource, не для LocalStorage.load»)
- Статус: partially-fixed (2026-12-12) — factory убран из source; `toFailure` + `*.freezed.dart` ещё содержат `_KeyNotFound`. См. `2026-12-12-local-storage-rereview.md`

## [low] Несогласованное логирование

- Где: decode / invalidType / io — есть `logger.e`; convert — только `toFailure()` без лога
- Почему: дыра в диагностике при падении `fromJson`
- Статус: open

## [low] Противоречие комментариев + фактический слой

- Где: `local_storage_error.dart` class-doc («маппится на границе repository») vs `toFailure()` («в DataSource») vs факт: маппинг уже в `LocalStorage`
- Что: `LocalStorage` отдаёт сразу `Failure`; `LocalStorageError` наружу не утекает
- Рекомендация: class-doc → «внутренний тип data-слоя; в Failure через `toFailure()` в LocalStorage / DataSource»
- Статус: **fixed** — class-doc и dartdoc `toFailure()` описывают вызов в `LocalStorage` / DataSource; варианты `invalidType` / `decode` / `io` / `convert` → `Failure.unexpected`

## [low] `var result` → `final`; можно `return TaskEither.Do(...)` без промежуточной переменной

- Статус: open

## [low] Нет публичного `clear`

- Где: API класса — только `_clearCorrupt`
- Почему: logout / reset onboarding обычно нужен явный reset
- Статус: open

## [info] `shared/datasources/` всё ещё вне `directory-structure.mdc`

- Статус: open

## [info] Форматирование

- Где: пустая строка внутри `invalidType(...)`; рваный отступ у первого `tryCatch`
- Статус: open

---

## Что ок сейчас

- Публичный контракт: `save` → `TaskEither<Failure, Unit>`, `load` → `TaskEither<Failure, Option<T>>` — соответствует fpdart и «нет ключа ≠ ошибка»
- Маппинг в `Failure` до выхода из shared helper — repository не видит `LocalStorageError`
- Clear встроен в цепочку (не fire-and-forget)
- Corrupt-политика на decode / invalidType / convert
- Freezed + `toFailure()` с осмысленными полями у вариантов

## Декомпозиция

По-прежнему **не нужна** нарезка на файлы. Достаточно одного хелпера recovery:

```dart
TaskEither<Failure, A> _clearThenLeft<A>(Failure failure) =>
    _clearCorrupt().andThen(() => TaskEither.left(failure));
```

и выровнять три ветки под него (убрать вложенный Do). Опционально позже — публичный `clear()` = `_clearCorrupt` без underscore.
