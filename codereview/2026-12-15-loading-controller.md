# Code review: `loading_controller.dart` (повторное)

Дата: 2026-12-15  
Контекст: повторное ревью после правок; предыдущий сеанс — `2026-03-15-loading-controller.md`  
Файлы:
- `lib/src/features/onboarding/presentation/loading/loading_controller.dart`
- `lib/src/features/onboarding/presentation/loading/loading_timings.dart`
- связанные: `loading_state.dart`, пустые `loading_screen.dart` / `loading_view.dart`

## Вердикт

Контроллер в целом **в хорошей форме** относительно прошлого ревью: маршрут исправлен, таймеры кумулятивные и отменяются в `onDispose`, навигация убрана из Notifier, флаг читается через Repository. Остаются интеграционный пробел (пустой smart), семантика имён таймингов, мелкий DX и soft-fail для `PackageInfo`.

## Статус прошлого ревью (`2026-03-15`)

| Finding | Статус |
| --- | --- |
| [critical] Инверсия `destination` | **fixed** (`seen ? login : introduce`) |
| [high] Три Timer сжимают фазы | **fixed** (абсолютные 500 / 1100 / 1900 ms) |
| [high] Таймеры без dispose | **fixed** (`ref.onDispose` → `cancel`) |
| [medium] Навигация внутри контроллера | **fixed** (только `destination` в state) |
| [medium] Мёртвые проверки перед `go` | **fixed** (код удалён) |
| [medium] Presentation → DataSource | **fixed** (`onboardingRepositoryProvider`) |
| [low] `PackageInfo` без `Failure` | **open** (см. ниже) |
| [low] Fallback `?? introduce` | **fixed** (навигации нет) |
| [info] Пустые screen/view | **open** (всё ещё пустые) |
| [info] Избыточный dartdoc | **fixed** |

## Findings (текущие)

### [high] `LoadingScreen` / `LoadingView` пустые — `destination` никто не потребляет

- Где: `loading_screen.dart`, `loading_view.dart` (пустые); контракт контроллера ~56–67
- Что: контроллер выставляет `destination` и `readyToNavigate`, но smart не делает `ref.listen` → `go`, dumb не рисует фазы
- Почему: cold start по roadmap §2.1 не завершён; без screen пользователь застрянет на `/loading`
- Решение: smart — `watch` + `listen(readyToNavigate)` → `context.go` / router; dumb — props `phase` / `version`
- Статус: open (WIP, не баг контроллера, но блокер фичи)

### [medium] Неиспользуемый импорт `app_router.dart`

- Где: `loading_controller.dart` строка 5
- Что: импортирован `app_router.dart`, используется только `AppRoute` из `app_routes.dart`
- Почему: лишняя связь presentation → конфиг роутера; шум анализатора / риск циклов
- Решение: удалить импорт `app_router.dart`
- Статус: open

### [medium] Имена `LoadingTimings` читаются как длительности фаз, значения — абсолютные

- Где: `loading_timings.dart`; использование в `Timer(...)` от t=0 после await
- Что: `startToMiddle` / `middleToDone` / `doneHold` при значениях 500 / 1100 / 1900 — это метки от старта, не «длительность middle = 1100»
- Почему: следующий правщик легко «исправит» обратно в 500/600/800 и снова сожмёт Done
- Решение: переименовать (`toMiddle` / `toDone` / `toNavigate`) **или** явный комментарий «абсолютно от t=0»; либо один планировщик с последовательными `Duration` фаз
- Статус: open

### [low] `PackageInfo.fromPlatform()` без soft-fail / `Failure`

- Где: `build()` ~37–38
- Что: исключение → `AsyncError` сырого типа; splash может упасть из‑за версии
- Почему: prefs уже soft-fail; версия на splash не критична
- Решение: `try/catch` → fallback `'—'` / константа из pubspec; либо `TaskEither` → не ронять весь экран
- Статус: open

### [low] В state как `version` кладётся `buildNumber`

- Где: ~38–39, `LoadingState.initial(version: buildNumber)`
- Что: поле названо `version`, в UI-доке — «строка версии»; фактически только build number
- Почему: на Done в макете обычно `1.0.0` или `1.0.0 (42)`, не голый build
- Решение: `packageInfo.version` или `'$version+$buildNumber'` по макету
- Статус: open

### [low] `///` внутри тела `build()`

- Где: комментарии перед таймерами (~41, 48, 55)
- Что: documentation-comment syntax у statement’ов; dartdoc ничего не документирует
- Решение: заменить на `//`
- Статус: open

### [info] Избыточный dartdoc класса

- Где: блок над `@riverpod class`
- Что: пересказывает `LoadingState` / `LoadingPhase` вместо 2–3 предложений об ответственности контроллера
- Статус: fixed — описание сжато до ответственности контроллера (фазы, destination, навигация в smart)

### [info] Резолв маршрута всё ещё inline

- Где: ternary ~64–65
- Что: работает верно; для тестов удобнее `AppRoute resolveLoadingDestination(bool)`
- Статус: accepted (nice-to-have)

## Что сделано хорошо

- Поток UI → Notifier → Repository соблюдён
- Side-effect навигации вынесен из Notifier (контракт через `destination`)
- Cancel таймеров в `onDispose` — корректный lifecycle для autoDispose AsyncNotifier
- `onboardingSeen` уже в первом `AsyncData` — UI может показать контент, не дожидаясь последнего тика
- Guards `if (current == null) return` в колбэках — безопасны при dispose/error

## Рекомендуемый следующий шаг

1. Убрать unused import; поправить имена/доки таймингов.
2. Реализовать `LoadingScreen` (`listen` → navigate) + `LoadingView` (фазы).
3. Уточнить строку версии и soft-fail `PackageInfo`.
