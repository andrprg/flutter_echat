# LoadingScreen: `ref.listen` и уже готовый `destination`

Навигация со splash решается только по снимку `LoadingState`: фаза, `destination`, `readyToNavigate`. Локальный `phase` из `build` для перехода не нужен.

## Что делает код

```dart
ref.listen(loadingControllerProvider, (previous, next) {
  _goIfReady(context, next);
});
_goIfReady(context, asyncState);
```

Файл: `lib/src/features/onboarding/presentation/loading/loading_screen.dart`.

`ref.listen` в `build` у `ConsumerWidget` вызывает callback только на **следующее** изменение. В Riverpod 3 у этого `listen` нет параметра `fireImmediately`: подписка в `build` переживает rebuild, и немедленный вызов срабатывал бы на каждой перерисовке.

Поэтому экран дополнительно проверяет текущий `asyncState`. Если виджет открылся или пересобрался уже с готовым `destination`, переход всё равно будет назначен.

`_goIfReady` ставит `context.goNamed` в `addPostFrameCallback`: и `listen`, и проверка снимка выполняются во время `build`, а навигация в этой фазе недопустима.

## Как это выглядит на таймлайне

Контроллер разносит события во времени:

```dart
Future<void> _runTimeline(bool isOnboardingSeen) async {
  await _wait(LoadingTimings.startToMiddle);
  _setPhase(LoadingPhase.middle);

  await _wait(LoadingTimings.middleToDone);
  _setPhase(LoadingPhase.done);

  await _wait(LoadingTimings.doneHold);
  _setDestination(isOnboardingSeen);
}
```

Файл: `lib/src/features/onboarding/presentation/loading/loading_controller.dart`.

1. Фаза `middle`. Перехода нет: `destination` ещё `null`.
2. Контроллер ставит `phase: done`. `readyToNavigate` ещё `false`.
3. Через `doneHold` контроллер ставит `destination`.
4. `listen` вызывает `_goIfReady` с новым снимком.
5. После кадра `goNamed` уводит на Introduce или Login.

Пауза после Done нужна, чтобы кадр с полным логотипом не мелькал. Для навигации она больше не обязательна: решение смотрит только `next.value` / текущий снимок.

## Когда проверка текущего снимка нужна

Если `phase: done` и `destination` уже лежат в провайдере в момент подписки, одного `listen` мало: callback молчит, пока значение снова не изменится. Без `_goIfReady(context, asyncState)` пользователь остался бы на splash.

Тот же случай — повторный `build` после готового состояния, когда провайдер больше не эмитит новое значение.
