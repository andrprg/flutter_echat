# LoadingScreen: что происходит на каждом шаге

Холодный старт `/loading` по шагам. «Кадр» здесь — момент, когда меняется состояние или вызывается `LoadingScreen.build`. Между этими моментами Flutter всё равно рисует экран, но `LoadingScreen.build` повторно не вызывается, пока не сработает `watch`.

Файл экрана: `lib/src/features/onboarding/presentation/loading/loading_screen.dart`.

Внутри каждого `build` порядок один и тот же:

1. `ref.watch(appBreakpointProvider)` — размеры логотипа.
2. `ref.watch(loadingControllerProvider)` — текущий снимок и подписка на перерисовку.
3. Из снимка считаются `phase` и `version`.
4. `ref.listen(...)` — регистрируется callback навигации. Сам callback сейчас не вызывается.
5. Собирается `Scaffold` + `LoadingView`.

В начале следующего `build` старый `listen` закрывается и ставится заново. Поэтому callback всегда видит `phase` из **последнего завершённого** `build`.

---

## Шаг 1. Первый `build`, контроллер ещё грузится

Открывается `/loading`. Flutter вызывает `LoadingScreen.build`.

`watch` запускает `LoadingController`. У `AsyncNotifier` сначала `AsyncLoading`.

| Что в экране | Значение |
| --- | --- |
| `asyncState` | `AsyncLoading` |
| `phase` | `start` |
| `version` | `—` |
| `listen` | подписан, callback ещё не вызывался |

`LoadingView` рисует приглушённый знак. Перехода нет.

Параллельно контроллер читает версию и флаг онбординга.

---

## Шаг 2. Контроллер отдал первый снимок

`LoadingController.build` возвращает `LoadingState` с `phase: start`, реальной версией, `destination: null`. Затем запускает таймлайн.

Провайдер уведомляет подписчиков **сразу**:

1. `watch` помечает экран: нужен новый `build`.
2. `listen` вызывает callback с `next` = Start, `destination == null`.

В callback замыкание ещё от шага 1: `phase == start`. Условие `phase == done && readyToNavigate` ложно. `goNamed` нет.

Потом Flutter вызывает `build` ещё раз.

| Что в экране | Значение |
| --- | --- |
| `asyncState` | `AsyncData`, фаза `start` |
| `phase` | `start` |
| `version` | например `1.0.0` |
| замыкание `listen` | теперь `phase == start` уже с этого кадра |

На экране тот же Start, но версия уже настоящая. Дальше ~500 мс `LoadingScreen.build` не вызывается.

---

## Шаг 3. Через 500 мс фаза Middle

Контроллер ставит `phase: middle`.

Снова сначала уведомления, потом перерисовка:

1. `listen` срабатывает. `next.phase == middle`, `destination` ещё `null`.
2. В замыкании прошлого `build` всё ещё `phase == start`. Перехода нет.
3. `watch` запускает новый `build`.
4. Экран читает `middle`, рисует яркий знак. `LoadingView` 350 мс анимирует scale/opacity.
5. Новый `listen` замыкает уже `phase == middle`.

Дальше ~600 мс экран живёт в Middle. `LoadingScreen.build` снова молчит.

---

## Шаг 4. Фаза Done

Контроллер ставит `phase: done`. `destination` всё ещё `null`.

1. `listen`: `next.phase == done`, но `readyToNavigate == false`. В замыкании ещё `middle`. Перехода нет.
2. Новый `build`: `phase == done`.
3. `LoadingView` показывает полный логотип, слоган и версию.
4. Новый `listen` замыкает `phase == done`.

Это как раз пауза 800 мс: экран уже в Done, замыкание уже с `done`, маршрута ещё нет.

---

## Шаг 5. Через 800 мс выставляется маршрут

Контроллер пишет `destination`: `introduce` или `login`. `readyToNavigate` становится `true`. Фаза остаётся `done`.

1. `listen` срабатывает с этим `next`.
2. Замыкание уже от шага 4: `phase == done`.
3. Условие истинно, `context.mounted` истинно.
4. `context.goNamed(destination.name)` уводит на Introduce или Login.

`watch` тоже помечает экран на перерисовку, но маршрут уже меняется, и `LoadingScreen` снимается с дерева.

---

## Что видно на текущем коде

Навигация на шаге 5 проходит, потому что между Done и `destination` есть отдельный `build`. Callback шага 5 смотрит `phase` из шага 4, а `destination` — из `next`.

Если бы `done` и `destination` пришли одним снимком, `listen` сработал бы со старым замыканием (`middle` или `start`), переход бы не случился, а следующий `build` только зарегистрировал бы новый `listen`, не вызвав его сразу.

Между шагами 2–5 `LoadingScreen.build` вызывается только когда меняется `loadingControllerProvider` или breakpoint. Анимация Middle на 350 мс идёт уже внутри `LoadingView`, без нового решения о навигации.

---

## Что значит «в замыкании прошлого build всё ещё phase == start»

Имеется в виду локальная переменная `phase` из `build` и условие внутри `listen`, которое её читает.

```dart
final phase = switch (asyncState) {
  AsyncData(:final value) => value.phase,
  AsyncLoading() => LoadingPhase.start,
  AsyncError() => LoadingPhase.start,
};

ref.listen(loadingControllerProvider, (previous, next) {
  final destination = next.value?.destination;
  final readyToNavigate = next.value?.readyToNavigate ?? false;
  if (phase == LoadingPhase.done &&
      readyToNavigate &&
      destination != null &&
      context.mounted) {
    context.goNamed(destination.name);
  }
});
```

Файл: `lib/src/features/onboarding/presentation/loading/loading_screen.dart`, строки 18–38.

`phase` создаётся в `build` на строках 18–22. Callback на строках 30–38 эту переменную не получает аргументом: он запоминает её из того `build`, в котором был зарегистрирован `listen`. Это и есть замыкание.

На шаге 3 происходит так:

1. Последний завершённый `build` был на шаге 2. Там `asyncState` ещё Start, поэтому `phase == LoadingPhase.start`.
2. Этот `build` повесил `listen`. Callback запомнил `phase == start`.
3. Контроллер ставит `phase: middle`.
4. Riverpod сразу вызывает callback. Новый `build` ещё не начался.
5. Строка 33 проверяет старое `phase == LoadingPhase.done`. Сейчас там `start`, условие ложно.
6. Уже после этого `watch` запускает новый `build`, где `phase` станет `middle`.

`next` в этот момент уже новый: `next.value?.phase == middle`. Но строка 33 смотрит не на `next`, а на локальный `phase` прошлого кадра.

На шаге 3 перехода нет ещё и по второй причине: `destination` всё ещё `null`, поэтому `readyToNavigate` ложно. Фраза про замыкание описывает именно строку 33: какое значение `phase` видит callback в момент смены Start → Middle.
