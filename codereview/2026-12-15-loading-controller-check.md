# Check: `loading_controller.dart` после правок

Дата: 2026-12-15  
Контекст: проверка фикса относительно `2026-12-15-loading-controller-rereview-3.md`  
Файл: `lib/src/features/onboarding/presentation/loading/loading_controller.dart`  
Analyzer: `dart analyze …/loading_controller.dart` → **No issues found**

## Вердикт

Главный баг прошлого ревью (**`ref` после dispose в `_wait`**) **снят**: `ref.onDispose` из wait убран, в Do передаётся `disposed`, последующие шаги после dispose быстро no-op. Контроллер в целом ок для контракта splash; остались неотменяемый `Future.delayed`, пустые screen/view и мелочи версии.

## Статус findings из rereview-3

| Finding | Статус |
| --- | --- |
| [high] `ref` после dispose в `_wait` | **fixed** |
| [high] Пустые screen/view | open |
| [medium] Cancel = successful complete / цепочка | **fixed** по сути: следующие `_wait(..., disposed: true)` выходят сразу; активный delay доживает |
| [low] `disposed` аргументом | open (работает, т.к. читается после каждого await) |
| [low] Много `onDispose` в `_wait` | **fixed** |
| [low] `PackageInfo` / `buildNumber` | open |

## Что проверено и ок

- Вызовы: `_wait(duration, disposed)` / `_setPhase` / `_setDestination` согласованы
- После dispose цепочка не трогает `ref`
- `_setPhase` / `_setDestination` не пишут state при `disposed` / `state.value == null`
- Destination: `seen ? login : introduce`
- Тайминги последовательные 500 / 600 / 800
- Analyzer без замечаний

## Оставшиеся замечания

### [high] `LoadingScreen` / `LoadingView` пустые

- Без изменений: `destination` никто не потребляет
- Статус: open

### [low] Активный `Future.delayed` не отменяется

- Где: `_wait` ~74–77
- Что: если dispose во время первого wait, delay досыпает до конца duration (до 800 ms), затем шаги no-op
- Почему: не падает и не пишет state; лёгкая задержка освобождения notifier
- Решение (опционально): снова `Timer`+cancel **или** `if (disposed) return` сразу после `delayed`
- Статус: open (не блокер)

### [low] `PackageInfo` без soft-fail; `version` = `buildNumber`

- Статус: open

### [info] Явный `if (disposed) return` в Do

- Сейчас достаточно проверок в хелперах; явный break в Do чуть читаемее
- Статус: accepted

## Итог

Можно идти дальше к `LoadingScreen` / `LoadingView`. Отмена delay и soft-fail версии — по желанию, не стопят контракт контроллера.
