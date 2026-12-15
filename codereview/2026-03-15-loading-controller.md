# Code review: `loading_controller.dart`

Дата: 2026-03-15  
Контекст: контроллер splash Loading (холодный старт); связанный контракт — `loading_state.dart`, `loading_timings.dart`, roadmap §2.1  
Файлы:
- `lib/src/features/onboarding/presentation/loading/loading_controller.dart`
- `lib/src/features/onboarding/presentation/loading/loading_timings.dart` (тайминги фаз)

## Вердикт

Логика cold start понятна по намерению (версия → prefs → фазы → маршрут), но в текущем виде есть **инверсия маршрута**, **некорректная шкала таймеров** и **навигация/таймеры без dispose**. Файловая декомпозиция умеренная: вынести планировщик фаз и резолв destination; навигацию оставить smart-экрану.

## Findings

### [critical] Инверсия `destination` относительно roadmap

- Где: `loading_controller.dart` ~57–58
- Что: `isOnboardingSeen ? AppRoute.introduce : AppRoute.login`
- Почему: по `docs/roadmap.md` после Done: `onboardingSeen == false` → `/introduce`, `true` → `/login`. Сейчас наоборот — повторный онбординг для уже видевших и пропуск Introduce для новых.
- Решение: `isOnboardingSeen ? AppRoute.login : AppRoute.introduce` (или чистая функция `resolveLoadingDestination(bool)`).
- Статус: fixed (см. `2026-12-15-loading-controller.md`)

### [high] Три `Timer` стартуют от t=0 — фазы сжимаются

- Где: таймеры на 500 / 600 / 800 ms; `LoadingTimings`
- Что: все таймеры создаются сразу после await. Фактическая шкала: middle@500 → done@600 (всего 100 ms middle) → navigate@800 (hold Done ~200 ms). Имена `startToMiddle` / `middleToDone` / `doneHold` читаются как **длительности фаз**, а не абсолютные метки.
- Почему: анимация не совпадёт с макетом; Done почти не виден.
- Решение: либо кумулятивные абсолютные константы (`toMiddle=500`, `toDone=1100`, `toNavigate=1900`), либо цепочка `Future.delayed` / один планировщик с последовательными шагами.
- Статус: fixed (значения 500 / 1100 / 1900; имена всё ещё двусмысленны — см. повторное ревью)

### [high] Таймеры не отменяются при dispose

- Где: `Timer(...)` в `build()` без `ref.onDispose`
- Что: при уходе с `/loading` / invalidate провайдера колбэки всё ещё могут вызвать `state = ...` и `appRouter.go`.
- Почему: риск обновления disposed notifier и лишней навигации.
- Решение: хранить `Timer`s / `CancelableOperation` и `cancel` в `ref.onDispose`.
- Статус: fixed

### [medium] Навигация внутри контроллера

- Где: `ref.read(appRouterProvider).go(...)` в колбэке таймера
- Что: Notifier сам пушит маршрут. По слоям smart (`loading_screen`) должен слушать `readyToNavigate` / `destination` и вызывать `context.go` / router.
- Почему: сложнее тестировать; двойная ответственность (анимация + routing side-effect); при redirect в `GoRouter` возможен конфликт.
- Решение: в таймере только `copyWith(destination: ...)`; в `LoadingScreen` — `ref.listen` → `go`.
- Статус: fixed

### [medium] Мёртвые / неверные проверки перед `go`

- Где: ~61–62
- Что: `if (state.value?.destination == null) return;` сразу после присвоения destination; `if (state.value?.readyToNavigate == null) return;` — у `bool` геттера `== null` бывает только когда `state.value == null`, не когда «не готов».
- Почему: создаёт ложное ощущение safety; не ловит `!readyToNavigate`.
- Решение: убрать; полагаться на локальную переменную `destination` после `copyWith`, либо `if (!next.readyToNavigate) return` в smart.
- Статус: fixed

### [medium] Presentation → DataSource в обход Repository

- Где: `ref.read(onboardingLocalDataSourceProvider)`
- Что: нарушает поток UI → Notifier → Repository → DataSource (`architecture-layers`). `OnboardingRepository` / impl пока пустые.
- Почему: при появлении репозитория контроллер придётся переписывать; контракт soft-fail размазан.
- Решение: читать флаг через `OnboardingRepository` (когда заполнят); до тех пор — явно пометить TODO / принять временный долг.
- Статус: fixed

### [low] `PackageInfo.fromPlatform()` без маппинга в `Failure`

- Где: начало `build()`
- Что: исключение → `AsyncError` сырого типа, не `Failure.displayMessage`.
- Почему: soft-fail для prefs осознан; для версии можно fallback (`'—'` / pubspec const) без падения splash.
- Статус: open (актуально в `2026-12-15-loading-controller.md`)

### [low] Fallback `?? AppRoute.introduce.name` после проверки destination

- Где: строка `go(...)`
- Что: при уже проверенном destination fallback маскирует баги и конфликтует с правилом «seen → login».
- Решение: `go(destination.name)` на не-null локальной переменной.
- Статус: fixed

### [info] Пустые `loading_screen` / `loading_view`

- Где: соответствующие файлы
- Что: слушать state и рисовать фазы пока некуда; контроллер опережает UI.
- Статус: open (всё ещё пустые; блокер фичи — повторное ревью)

### [info] Избыточный dartdoc класса

- Где: блок над `@riverpod class`
- Что: пересказывает API `LoadingState` / `LoadingPhase` вместо ответственности контроллера.
- Статус: open (косметика)

## Декомпозиция

| Часть | Выносить? | Куда / как |
| --- | --- | --- |
| Резолв маршрута | Да (функция) | `AppRoute resolveLoadingDestination(bool onboardingSeen)` рядом со state или в controller file |
| Планировщик фаз | Да (метод/класс) | `_LoadingPhaseScheduler` / приватные методы с `onDispose` cancel |
| Тайминги | Уже вынесены | Уточнить семантику: абсолютные кумулятивные vs длительности фаз |
| Навигация | Да (ответственность) | Только `LoadingScreen` через `ref.listen` |
| PackageInfo | Опционально | `@Riverpod` `appBuildNumber` в `utils/providers`, если переиспользуется |
| Repository | Да (архитектура) | Когда impl готов — убрать прямой DataSource |

Рекомендуемый целевой поток:

```
build(): version + onboardingSeen → LoadingState.initial
  → schedule phases (cancel on dispose)
  → на последнем тике: state.copyWith(destination: resolve(...))
LoadingScreen: listen readyToNavigate → go(destination)
LoadingView: рисует phase / version (dumb)
```

Файлы дробить сильнее не нужно: один controller + state + timings достаточно при чистых методах внутри.
