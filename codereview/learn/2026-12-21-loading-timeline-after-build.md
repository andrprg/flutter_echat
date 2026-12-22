# Таймлайн Loading: сначала снимок Start, потом фазы

Дата: 2026-12-21  
Контекст: разбор порядка `LoadingController.build()` и `_runTimeline`.  
Файл: `lib/src/features/onboarding/presentation/loading/loading_controller.dart`

Сейчас таймлайн стартует **внутри** `build()`, а первый снимок Start появляется только **после** `return`. Пока `build()` не закончился, писать фазы ещё некуда.

## Как Riverpod публикует state

`LoadingController` — `AsyncNotifier`. Пока `build()` не вернул значение, провайдер в `AsyncLoading`. У `AsyncLoading` без прошлого успеха `state.value == null`.

Цепочка такая:

1. Экран делает `watch` → контроллер создаётся, state = `AsyncLoading`.
2. `build()` читает версию и prefs (`await`).
3. `build()` должен **вернуть** `LoadingState` с `phase: start`.
4. Только после этого Riverpod кладёт `AsyncData(снимок Start)` и уведомляет экран.

Методы `_setPhase` и `_setDestination` опираются на уже опубликованный снимок:

```dart
void _setPhase(LoadingPhase phase) {
  if (!ref.mounted) return;
  final current = state.value;
  if (current == null) return;
  state = AsyncData(current.copyWith(phase: phase));
}
```

`copyWith` нужен текущий `LoadingState`: версия, `onboardingSeen`. Если `state.value == null`, метод **молча выходит**. Ошибки нет, повтора нет, фаза просто не записывается.

## Что делает код сейчас

```dart
unawaited(_runTimeline(isOnboardingSeen));

return LoadingState.initial(version: version)
    .copyWith(onboardingSeen: isOnboardingSeen);
```

Порядок в рантайме:

1. Вызвали `_runTimeline`. Функция `async`, доходит до первого `await _wait(...)` и отпускает управление.
2. `build()` делает `return` снимка Start.
3. Riverpod публикует `AsyncData`.
4. Через 500 мс таймер срабатывает, `_setPhase(middle)` уже видит `state.value`.

На текущих 500 мс это сходится: к моменту первой записи state уже `AsyncData`. Контракт всё равно неверный: таймлайн запущен **до** публикации Start и надеется, что пауза успеет.

## Когда это ломается

Сломается, если первая запись фазы случится, пока `build()` ещё не отдал снимок.

Пример: `_runTimeline` без начальной паузы или с нулевым ожиданием, и `_setPhase` вызывается синхронно в начале:

```dart
Future<void> _runTimeline(bool isOnboardingSeen) async {
  _setPhase(LoadingPhase.middle); // state.value ещё null
  ...
}
```

`unawaited(_runTimeline(...))` стартует функцию сразу. `_setPhase` видит `null` и выходит. Потом `build()` возвращает Start. Дальше таймлайн ждёт Middle→Done, но фаза так и осталась Start: первый `_setPhase` уже потерян. Splash может застрять.

Даже с `Future.delayed(Duration.zero)` защита держится на очереди событий Dart, а не на явном правиле «сначала Start, потом таймлайн». Для теста с нулевыми `LoadingTimings` это уже лотерея порядка microtask / timer.

Отдельно: `return` — последняя команда `build()`. Написать «сначала return, потом `_runTimeline`» нельзя: код после `return` не выполнится. Поэтому старт **регистрируют до** `return`, а **выполняют после**.

## Что значит «опубликовать Start, потом таймлайн»

Нужный порядок:

1. Собрать снимок Start.
2. Отложить запуск таймлайна.
3. Вернуть снимок из `build()`.
4. Riverpod ставит `AsyncData(Start)`.
5. Только тогда стартует `_runTimeline`, и `_setPhase` уже видит `state.value`.

Регистрация до `return` нужна, иначе таймлайн никто не запустит. Отложенный колбэк гарантирует шаг 5.

## Почему `scheduleMicrotask` и `Future(() {})` — не одно и то же

Очереди Dart, упрощённо:

1. синхронный код;
2. microtask (`scheduleMicrotask`, завершение `async`);
3. event queue (`Timer`, `Future(() {})`, `Future.delayed`).

Когда `async build()` делает `return snapshot`, результат тоже уходит в microtask: Riverpod публикует `AsyncData` не в той же синхронной точке, а чуть позже.

### `scheduleMicrotask(() => _runTimeline(...))` перед `return`

```dart
scheduleMicrotask(() => unawaited(_runTimeline(isOnboardingSeen)));
return snapshot;
```

Сначала в очередь попадает ваш microtask, потом — завершение `build()`. Microtask’и идут FIFO: таймлайн может стартовать **раньше**, чем Riverpod запишет `AsyncData`. Если `_runTimeline` сразу вызовет `_setPhase`, снова `state.value == null`. Сейчас спасает только то, что первая строка — `await _wait(...)`.

### `Future(() => _runTimeline(...))` перед `return`

```dart
unawaited(Future(() => _runTimeline(isOnboardingSeen)));
return snapshot;
```

`Future(() {})` ставит задачу в **event queue**. Сначала отрабатывают microtask’и, в том числе публикация `AsyncData`. Потом стартует таймлайн, и снимок Start уже на месте. Для этой задачи это надёжнее, чем `scheduleMicrotask`.

### `addPostFrameCallback`

Тоже сработает: кадр будет после публикации state. Контроллеру тогда нужен Flutter binding, для notifier это лишняя связка.

## Как может выглядеть `build()`

```dart
final snapshot = LoadingState.initial(version: version)
    .copyWith(onboardingSeen: isOnboardingSeen);

unawaited(Future(() => _runTimeline(isOnboardingSeen)));
return snapshot;
```

И внутри таймлайна после каждого `await` по-прежнему проверять `ref.mounted`, чтобы после ухода с экрана не писать в disposed notifier.

Имеет смысл и страховка в `_setPhase`: если `state.value == null`, не глотать вызов молча, а хотя бы не считать таймлайн успешно продвинутым. Основной фикс всё же в порядке запуска, а не в повторной попытке записи.

Кратко: Start должен стать `AsyncData` до первой смены фазы. `return` публикует снимок, отложенный `Future(() => _runTimeline(...))` запускает часы уже после этой публикации.
