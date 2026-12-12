# Ревью: `LocalStorage` + `LocalStorageError`

Дата: 2026-12-11  
Контекст: `lib/src/shared/datasources/local_storage.dart`, `lib/src/utils/exceptions/local_storage_error.dart`  
Связано: `codereview/2026-12-11-local-storage-error.md` (ранний ревью только error-типа)  
**Повторное ревью:** `codereview/2026-12-11-local-storage-rereview.md` ← актуальные open-пункты

## [critical] `load()` проглатывает ошибки → `null`

- Статус: **fixed** (rereview) — `TaskEither<Failure, Option<T>>`

## [high] Асимметрия API `save` / `load`

- Статус: **fixed** (rereview) — оба `TaskEither<Failure, …>`

## [high] Fire-and-forget `_clearCorrupt().run()`

- Статус: **fixed** (rereview) — `await $(_clearCorrupt())` / `orElse`

## [medium] `keyNotFound` как ошибка при типичном cache-сценарии

- Статус: **fixed** (rereview) — `Right(none())`

## [medium] Очистка corrupt только для `invalidType`

- Статус: **fixed** (rereview) — также decode / convert

## [medium] Двойное логирование в `load`

- Статус: **fixed** (rereview) — финальный `match` убран

## [medium] `StackTrace` не передаётся в logger

- Статус: open — см. rereview

## [medium] Небезопасный каст после `is! Map`

- Статус: open — см. rereview

## [low] Противоречие в комментариях `LocalStorageError`

- Статус: **fixed** — class-doc: внутренний тип data-слоя, `toFailure()` в `LocalStorage` / DataSource

## [low] `var result` вместо `final`

- Статус: open — см. rereview

## [low] Нет публичного `clear` / `contains`

- Статус: open — см. rereview

## [info] Расположение `shared/datasources/`

- Статус: open — см. rereview
