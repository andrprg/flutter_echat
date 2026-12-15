# Check: `loading_controller.dart` (повторная проверка)

Дата: 2026-12-15  
Контекст: после упрощения (без fpdart `Task`, `ref.mounted`); прошлый check — `2026-12-15-loading-controller-check.md`  
Файл: `lib/src/features/onboarding/presentation/loading/loading_controller.dart`  
Analyzer: **No issues found**

## Вердикт

Контроллер **в хорошем состоянии**: таймлайн читаемый, защита через `ref.mounted`, провайдер репозитория вынесен отдельно, destination/фазы корректны. Блокер фичи по-прежнему вне файла — пустые screen/view. Мелочи: неотменяемый delay, `PackageInfo`, `buildNumber`.

## Статус прошлых findings

| Finding | Статус |
| --- | --- |
| `ref` после dispose / хрупкий `disposed` | **fixed** → `ref.mounted` |
| fpdart `Task.Do` + cancel Completer | **убрано** (упрощение; ок) |
| Unused `app_router` | fixed (ранее) |
| Presentation → отдельный provider | **улучшено** (`onboarding_repository_provider.dart`) |
| Пустые screen/view | open |
| Неотменяемый `Future.delayed` | open (low) |
| `PackageInfo` / `buildNumber` | open (low) |

## Что ок

- `_runTimeline`: последовательные фазы, без лишней абстракции
- `_setPhase` / `_setDestination`: `if (!ref.mounted) return` + null-check state
- Destination: `seen ? login : introduce`
- `phase: done` выставляется до `doneHold`; destination не дублирует phase
- Ранний `return` initial state + `unawaited` таймлайна
- Analyzer чистый

## Оставшееся

### [high] `LoadingScreen` / `LoadingView` пустые

- `destination` / фазы никто не потребляет
- Статус: open

### [low] `Future.delayed` не отменяется при dispose

- После unmount delay досыпает, затем early return по `!ref.mounted`
- Безопасно для state; лёгкая задержка GC notifier
- Статус: open (не блокер)

### [low] `PackageInfo` без soft-fail; `version` = `buildNumber`

- Статус: **fixed** — `_readAppVersion()`: `packageInfo.version`, fallback `'—'` при ошибке / пустой строке

## Итог

Контроллер можно считать готовым к интеграции со smart/dumb. Дальше — `LoadingScreen` (`listen` → `go`) и `LoadingView`.
