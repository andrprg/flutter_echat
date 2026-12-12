# Code review: `loading_state.dart`

Дата: 2026-12-12  
Контекст: UI state экрана Loading (холодный старт onboarding)  
Файлы: `lib/src/features/onboarding/presentation/loading/loading_state.dart`

## Вердикт

Модель компактная и уместна как один файл (`LoadingPhase` + `LoadingState`). **Файловую декомпозицию не делать.** Нужна лёгкая правка контракта полей: убрать дублирующий флаг навигации и зафиксировать инварианты.

## Findings

### [medium] Дублирование `readyToNavigate` и `destination`

- Где: `LoadingState.readyToNavigate`, `LoadingState.destination`
- Что: два поля описывают одно событие «можно уходить». Возможны несогласованные снимки: `readyToNavigate: true` при `destination: null`, или наоборот.
- Почему: smart будет смотреть оба поля; баг навигации легко пропустить. В Freezed инвариант не enforced.
- Решение: только `AppRoute? destination`; геттер `readyToNavigate => destination != null`. См. rereview.
- Статус: fixed

### [medium] Нет канала ошибки (`Failure?`)

- Где: `LoadingState` (сравнение с `LoginState` в `architecture_echat.md` §7.4)
- Что: в state нет `Failure? error`. Сейчас datasource глотает I/O (`fold` → `false`), поэтому UI не узнает о сбое prefs.
- Почему: по правилам слоёв ошибки доходят до UI через `Failure.displayMessage`. Soft-fail допустим осознанно — тогда это надо явно задокументировать в state/controller; иначе добавить `Failure?`.
- Решение: принят soft-fail — splash не показывает ошибку prefs; `Failure?` в `LoadingState` не добавляем. Контракт зафиксирован в dartdoc `LoadingState` / `isOnboardingSeen`; на Left — `logger.w` о soft-fail (I/O уже логирует `LocalStorage`). Запись `setOnboardingSeen` по-прежнему `TaskEither`.
- Статус: fixed

### [low] Трёхсостояние через `bool? onboardingSeen`

- Где: `bool? onboardingSeen`
- Что: `null` = «ещё не прочитано», `true`/`false` = результат. Работает, но неочевидно без комментария (комментарий уже есть — ок).
- Почему: при росте логики удобнее явный статус (`unread` / `seen` / `unseen`) или `Option` + отдельный `isPrefsLoaded`. Не блокер при текущем soft cold start.
- Статус: accepted

### [low] Нет фабрики начального состояния

- Где: `LoadingState`
- Что: нет `LoadingState.initial({required String version})` с `phase: start`, `readyToNavigate: false`, `onboardingSeen: null`.
- Почему: контроллер (пока пустой) иначе размажет defaults по `build()`.
- Решение: добавлен `LoadingState.initial({required String version})`.
- Статус: fixed

### [info] Импорт `AppRoute` в presentation state

- Где: импорт `app_routes.dart`
- Что: UI state знает о маршрутах. Это сознательно (комментарий в `app_routes.dart`: без циклов с `app_router`).
- Почему: ок для smart-навигации; не тащить `GoRouter` / path-строки в state.
- Статус: accepted

## Декомпозиция

| Вариант | Нужно? |
| --- | --- |
| Вынести `LoadingPhase` в отдельный файл | Нет — enum только для этого экрана |
| Sealed Freezed-union вместо плоского state | Опционально, если хочется type-safe «pending vs ready» |
| Разбить на несколько state-классов | Нет — ~5 полей, одна ответственность |

Достаточно уточнить поля внутри текущего файла.
