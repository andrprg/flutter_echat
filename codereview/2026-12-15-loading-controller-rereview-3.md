# Code review: `loading_controller.dart` (повторное №3)

Дата: 2026-12-15  
Контекст: добавлена отмена ожидания через `Timer`+`Completer` в `_wait`; убран импорт `app_router`. Предыдущие: `…-rereview-2.md`, `2026-12-15-loading-controller.md`  
Файлы:
- `lib/src/features/onboarding/presentation/loading/loading_controller.dart`
- `lib/src/features/onboarding/presentation/loading/loading_timings.dart`
- связанные: пустые `loading_screen.dart` / `loading_view.dart`

## Вердикт

Контроллер почти готов по контракту cold start: фазы, destination, Repository, без навигации в Notifier. Отмена delay через `Timer` — правильное направление, но **после dispose цепочка `Task.Do` продолжает шаги и снова вызывает `ref` в `_wait`** — это главный дефект текущей версии. Плюс по-прежнему пустой smart и soft-fail версии.

## Статус предыдущих findings

| Finding | Было (rereview-2) | Сейчас |
| --- | --- | --- |
| Пустые screen/view | open | open |
| Delay не отменяется | open | **частично**: Timer cancel есть; цепочка не останавливается |
| Unused `app_router` | open | **fixed** |
| `disposed` параметром | open | open |
| `PackageInfo` soft-fail | open | open |
| `buildNumber` как `version` | open | open |
| Последовательные тайминги | fixed | fixed |
| Destination / Repository | fixed | fixed |

## Findings (текущие)

### [high] После dispose `Task.Do` продолжает и дергает `ref` в следующих `_wait`

- Где: `build()` ~34–42; `_wait` ~74–84
- Что: при dispose активный `_wait` делает `timer.cancel()` и **`done.complete()`** (успех). Цепочка идёт дальше: `_setPhase` (no-op по флагу) → снова `_wait` → внутри **`ref.onDispose(...)`** уже после dispose провайдера
- Почему: в Riverpod использование `ref` после dispose обычно падает (`Cannot use the Ref after it has been disposed`) или ведёт себя непредсказуемо; fire-and-forget `unawaited` это не ловит
- Решение (любое из):
  1. В `Do` после каждого wait: `if (disposed) return;` и в начале `_wait`: если `disposed` — сразу выйти **без** `ref.onDispose`
  2. На dispose завершать Completer через `completeError` / свой cancel-token и обрывать Do
  3. Один планировщик + один `onDispose`, без регистрации `onDispose` на каждый wait
- Статус: open

### [high] `LoadingScreen` / `LoadingView` пустые

- Где: соответствующие файлы; контракт `destination` / `readyToNavigate`
- Что: smart не делает `listen` → `go`, dumb не рисует фазы
- Почему: фича cold start не закрыта по roadmap
- Статус: open (блокер фичи)

### [medium] `_wait` на dispose **успешно** завершает ожидание

- Где: ~79–82 `done.complete()`
- Что: отмена неотличима от истечения таймера; Do не знает, что надо выйти
- Почему: усиливает баг выше; семантика «cancel» = «успех»
- Решение: `completeError` + обработка, или флаг `disposed` перед следующим шагом (обязательно)
- Статус: open

### [low] `bool disposed` передаётся аргументом

- Где: `_setPhase(..., disposed)`, `_setDestination(disposed, ...)`
- Что: снимок `bool` в момент вызова; сейчас после `await` обычно актуален, но хрупко
- Решение: читать внешний `var disposed` из замыкания; в Do — явные `if (disposed) return`
- Статус: open

### [low] Несколько `ref.onDispose` на каждый `_wait`

- Где: `_wait` регистрирует listener при каждом вызове (до 3 за прогон) + один на флаг
- Что: работает при живом `ref`, но шумно и провоцирует баг после dispose
- Решение: один cancel-token / один `Timer?` / список таймеров в `build` + один `onDispose`
- Статус: open

### [low] `PackageInfo.fromPlatform()` без soft-fail

- Где: ~28–29
- Что: исключение → `AsyncError` на весь splash
- Решение: try/catch → fallback `'—'`
- Статус: open

### [low] В `version` кладётся `buildNumber`

- Где: ~29, 45–46
- Что: макет/док — строка версии; фактически build number
- Решение: `packageInfo.version` или `'$version+$buildNumber'`
- Статус: open

### [info] Направление с `Timer`+`Completer` верное

- Что: отмена активного delay лучше голого `Future.delayed`
- Статус: accepted (нужна остановка всей цепочки)

## Что сделано хорошо

- Удалён лишний `app_router.dart`
- Последовательные `LoadingTimings` (500 / 600 / 800) согласованы с именами
- Навигация только через `destination`
- Repository, guards `state.value == null`
- Dartdoc класса по ответственности

## Рекомендуемый минимальный фикс dispose

```dart
unawaited(
  Task.Do(($) async {
    await $(_wait(LoadingTimings.startToMiddle));
    if (disposed) return;
    await $(_setPhase(LoadingPhase.middle)); // disposed из замыкания
    await $(_wait(LoadingTimings.middleToDone));
    if (disposed) return;
    await $(_setPhase(LoadingPhase.done));
    await $(_wait(LoadingTimings.doneHold));
    if (disposed) return;
    await $(_setDestination(isOnboardingSeen));
  }).run(),
);

// в _wait — не трогать ref, если уже disposed:
Task<void> _wait(Duration duration) => Task(() async {
  if (disposed) return;
  final done = Completer<void>();
  final timer = Timer(duration, () {
    if (!done.isCompleted) done.complete();
  });
  ref.onDispose(() {
    timer.cancel();
    if (!done.isCompleted) done.complete();
  });
  await done.future;
});
```

(плюс один общий `onDispose` для таймеров — ещё чище.)

## Следующий шаг

1. Обрыв Do после dispose + безопасный `_wait`.
2. Soft-fail версии / строка по макету.
3. `LoadingScreen` + `LoadingView`.
