# Code review: `loading_controller.dart` (повторное №2)

Дата: 2026-12-15  
Контекст: код переписан на `Task.Do` + последовательные `Future.delayed`; предыдущие сеансы — `2026-03-15-loading-controller.md`, `2026-12-15-loading-controller.md`  
Файлы:
- `lib/src/features/onboarding/presentation/loading/loading_controller.dart`
- `lib/src/features/onboarding/presentation/loading/loading_timings.dart`
- связанные: `loading_state.dart`, пустые `loading_screen.dart` / `loading_view.dart`

## Вердикт

Рефакторинг на последовательный `Task.Do` **удачный**: тайминги 500 / 600 / 800 снова читаются как длительности фаз и совпадают с использованием; dartdoc класса стал по делу; маршрут и Repository на месте. Главные риски сейчас — **неотменяемые delay’и после dispose** (удержание notifier ~2 с), пустой smart и мелочи (`app_router`, `PackageInfo`, `buildNumber`).

## Статус предыдущих findings

| Finding | Было | Сейчас |
| --- | --- | --- |
| Инверсия `destination` | fixed | fixed |
| Сжатие фаз (абсолютные Timer 500/600/800) | fixed абсолютными 1100/1900 | **переписано**: последовательные 500→600→800 — корректно |
| Cancel Timer в `onDispose` | fixed | **регрессия по отмене**: флаг `disposed` есть, delay не отменяется |
| Навигация в Notifier | fixed | fixed |
| Presentation → Repository | fixed | fixed |
| Семантика имён `LoadingTimings` | open (абсолютные vs имена) | **fixed** именами+последовательностью |
| `///` в теле `build` | open | fixed |
| Избыточный dartdoc | open → fixed в прошлом | fixed |
| Unused `app_router` | open | open |
| `PackageInfo` soft-fail | open | open |
| `buildNumber` как `version` | open | open |
| Пустые screen/view | open | open |

## Findings (текущие)

### [high] `LoadingScreen` / `LoadingView` пустые — `destination` никто не потребляет

- Где: `loading_screen.dart`, `loading_view.dart`; контракт ~65–70
- Что: контроллер выставляет `destination` / `readyToNavigate`, smart не слушает, dumb не рисует
- Почему: cold start по roadmap не закрыт; пользователь останется на `/loading` (когда маршрут подключат)
- Решение: `LoadingScreen` — `ref.watch` + `ref.listen` → `go`; `LoadingView` — props `phase` / `version`
- Статус: open (блокер фичи, не логики контроллера)

### [medium] Dispose только ставит флаг — `Future.delayed` не отменяется

- Где: `build()` ~27–44; `_wait` ~75
- Что: `ref.onDispose(() => disposed = true)` предотвращает запись в `state`, но цепочка `Task.Do` продолжает ждать до ~1.9 с. Методы `_setPhase` / `_setDestination` — instance methods → замыкание держит `this` (notifier) до конца цепочки
- Почему: после ухода с экрана / `invalidate` notifier не освобождается сразу; при частых rebuild лишняя работа. Раньше `Timer.cancel` обрывал ожидание
- Решение: `Timer` + cancel в `onDispose`, или `CancelableOperation` / свой `Completer`+cancel; либо читать `disposed` из внешней переменной в `_wait` и short-circuit (delay всё равно доживёт — лучше отмена)
- Статус: open

### [medium] Неиспользуемый импорт `app_router.dart`

- Где: строка 5
- Что: нужен только `AppRoute` из `app_routes.dart`; `app_router` тянет дерево экранов / `GoRouter`
- Почему: лишняя связь presentation → конфиг роутера
- Решение: удалить импорт `app_router.dart`
- Статус: open

### [low] `bool disposed` передаётся параметром (хрупкий контракт)

- Где: `_setPhase(..., disposed)`, `_setDestination(disposed, ...)`
- Что: сейчас безопасно, потому что параметр читается **после** каждого `await _wait` (актуальное значение `var`). Если кто-то заранее соберёт `Task` до wait или закэширует Task — флаг устареет
- Почему: легко сломать при рефакторинге; идиоматичнее замыкание на внешний `var` / `Object` flag без копирования `bool`
- Решение: не передавать `disposed` аргументом; внутри Task читать внешний `if (disposed) return`
- Статус: open

### [low] `PackageInfo.fromPlatform()` без soft-fail

- Где: ~30–31
- Что: исключение → весь `AsyncNotifier` в `AsyncError`; splash падает из‑за версии
- Почему: prefs soft-fail; версия не критична
- Решение: try/catch → fallback `'—'` / const
- Статус: open

### [low] В `version` кладётся `buildNumber`

- Где: ~31, 47
- Что: поле и макет ожидают строку версии; фактически только build number
- Решение: `packageInfo.version` или `'$version+$buildNumber'`
- Статус: open

### [info] `Task.Do` в presentation — ок, но нестандартно

- Где: ~36–44
- Что: fpdart `Task` для UI-таймлайна; Do-нотация соблюдена (`$`, без вложенного flatMap)
- Почему: читаемо; команде стоит принять как паттерн splash или упростить до async-метода `_runPhases()`
- Статус: accepted

### [info] Резолв маршрута inline

- Где: ~69
- Что: ternary корректен; `resolveLoadingDestination(bool)` — nice-to-have для тестов
- Статус: accepted

## Что сделано хорошо

- Последовательные длительности фаз: имена `LoadingTimings` снова соответствуют смыслу (middle виден 600 ms, Done hold 800 ms)
- Навигация не в Notifier — только `destination`
- Repository вместо DataSource
- Ранний `return` с `onboardingSeen` — UI не ждёт конца анимации для первого кадра
- Guards `disposed` / `state.value == null` перед мутацией state
- Dartdoc класса описывает ответственность, не API state

## Рекомендуемый следующий шаг

1. Отмена ожидания в `onDispose` (Timer / CancelableOperation).
2. Убрать `app_router` import; читать `disposed` из замыкания.
3. Soft-fail версии + строка по макету.
4. Реализовать `LoadingScreen` / `LoadingView`.
