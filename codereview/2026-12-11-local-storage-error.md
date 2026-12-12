# Ревью: `LocalStorageError`

Дата: 2026-12-11  
Контекст: `lib/src/utils/exceptions/local_storage_error.dart` (пока нигде не используется; `local_storage.dart` пустой).

## [high] Расхождение с потоком ошибок §10.2

- Где: `local_storage_error.dart` + комментарий «на границе repository маппится в Failure»
- Что: введён промежуточный sealed-тип data-ошибки; в `architecture_echat.md` §10.2 DataSource сразу делает `try/catch` → `throw Failure`, а `Either<Failure, T>` появляется только у repository
- Почему: лишний слой маппинга и риск, что `LocalStorageError` утечёт выше data; сейчас в проекте нет аналогов (`FirebaseException` → сразу `Failure`)
- Рекомендация: либо маппить в `Failure` уже в datasource (как в доке), либо явно задокументировать исключение для локального storage и добавить `toFailure()` / хелпер маппинга рядом
- Статус: **fixed** — `toFailure()` в `LocalStorage` / DataSource; class-doc больше не говорит про границу repository. Детали — в `2026-12-11-local-storage-rereview.md`

## [medium] Нет моста в `Failure`

- Где: `failures.dart` / `local_storage_error.dart`
- Что: нет `Failure.storage` / `Failure.cache` и нет маппера `LocalStorageError` → `Failure`
- Почему: без этого варианты (`notFoundKey` → `notFound`, `io`/`decode`/`invalidType` → `unexpected` или отдельный case) будут разъезжаться по репозиториям
- Статус: fixed — есть `toFailure()` (`keyNotFound` → `notFound`, остальное → `unexpected`). Отдельный `Failure.storage` по-прежнему нет (опционально)

## [medium] В вариантах мало диагностического контекста

- Где: `notFoundKey`, `invalidType`
- Что: `notFoundKey()` без имени ключа; `invalidType` только с `actual`, без ожидаемого типа
- Почему: при отладке SharedPreferences полезны `key` и `expected`/`actual`
- Рекомендация: `notFoundKey({required String key})`, `invalidType({required Type expected, required Type actual})` (и при желании `key`)
- Статус: fixed — `keyNotFound(key:)`, `invalidType(key/expected/actual)`, `decode`/`convert` с `key`+`error`

## [low] Имя `notFoundKey`

- Где: `LocalStorageError.notFoundKey`
- Что: неестественный порядок слов; привычнее `keyNotFound`
- Почему: единообразие с `userNotFound` и читаемость в `switch`
- Статус: fixed — переименовано в `keyNotFound`

## [low] Private union-классы vs публичные у `Failure`

- Где: `_KeyNotFound` и т.д. vs `NetworkFailure` / `NotFoundFailure`
- Что: у `Failure` публичные имена вариантов, у `LocalStorageError` — приватные
- Почему: не баг; для `is`-проверок и логов удобнее публичные имена, как у `Failure`
- Статус: open (косметика)

## Что ок

- Freezed `sealed` + `const LocalStorageError._()` — по правилу `freezed`
- Комментарии на русском
- Разделение data-ошибки и доменного `Failure` по смыслу понятно
- Поля `Object error` согласованы с `Failure.unexpected`
- Сгенерированный `*.freezed.dart` на месте
