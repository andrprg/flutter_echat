# Ревью: `LocalStorage` + `LocalStorageError` (2026-12-12, pass 3)

Контекст: `lib/src/shared/datasources/local_storage.dart`, `lib/src/utils/exceptions/local_storage_error.dart`  
Предыдущее: `2026-12-12-local-storage-rereview-2.md`  
Проверка: `dart analyze` — **0 errors**, 1× `info` (shadowing).

## Итог

Код **готов к использованию** с мелкими недочётами. Critical с pass 2 закрыт. Блокеров нет.

---

## Прогресс

| Пункт | Статус |
| --- | --- |
| Синтаксис `_clearCorrupt` | **fixed** |
| Публичный `clear()` | **fixed** |
| `keyNotFound` / freezed | **fixed** (ранее) |
| `var result`, лог convert | **fixed** (ранее) |

---

## [medium] `StackTrace` не в logger

- Где: все `(e, st)` в `tryCatch` (`save`, чтение, decode, `Map.from`, convert)
- Что: нет `stackTrace: st` в `logger.e`
- Статус: open

## [low] Shadowing `_clearThenLeft<T>`

- Где: строка 134; `avoid_shadowing_type_parameters`
- Рекомендация: `_clearThenLeft<R>(Failure failure)`
- Статус: fixed

## [low] Лог `Map.from` без `error` / `stackTrace`

- Где: строки 108–110 — сообщение есть, `e`/`st` не передаются
- Статус: fixed — `error: e`, `stackTrace: st`

## [low] Dartdoc `clear` скуп

- Где: `/// Очищает ключ.` — нет связи с `Failure` / когда вызывать (logout, reset)
- Статус: fixed

## [info] `shared/datasources/` вне `directory-structure.mdc`

- Статус: open

---

## Что ок

- API: `save` / `load` (`Option`) / `clear` → `TaskEither<Failure, …>`
- Corruption → `_clearThenLeft`, clear best-effort, исходный Failure сохраняется
- `LocalStorageError` согласован с freezed; маппинг только в `Failure.unexpected`
- Analyze чистый по errors
- Декомпозиция не нужна

## Рекомендация

Опциональный polish: `stackTrace: st` + переименовать generic у `_clearThenLeft`. Можно мержить/подключать к feature DataSource как есть.
