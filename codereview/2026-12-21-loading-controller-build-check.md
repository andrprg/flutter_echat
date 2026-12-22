# Проверка: `LoadingController.build()` (строки 25–42)

Дата: 2026-12-21  
Контекст: точечная проверка фрагмента `build()` в `loading_controller.dart`. Предыдущие логи: `2026-12-21-loading-presentation-rereview.md`, `2026-12-15-loading-controller-check-2.md`.  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_controller.dart` (строки 25–42)
- смежно: `loading_screen.dart`, `onboarding_repository.dart`, `onboarding_repository_impl.dart`, `shared_preferences_provider.dart`, `failures.dart`

Analyzer:

- `loading_controller.dart:39` — warning: `st` не используется
- `loading_screen.dart:43` — error: `Undefined name 'state'` (экран сейчас не собирается)

## Вердикт

Успешный путь `build()` читает версию и флаг онбординга, кладёт снимок в `LoadingState` и стартует таймлайн. Обёртка ошибок в этом фрагменте неполная: `Exception` и `Object` обрабатываются по-разному, стек теряется, готовый `Failure` оборачивается повторно. Таймлайн стартует до возврата из `build()`. Экран ошибки контроллера сейчас не показывает: `LoadingScreen` не компилируется.

Реальный путь в `catch`: `sharedPreferencesProvider` без override кидает `UnimplementedError` (`Error`, не `Exception`). Чтение версии и `isOnboardingSeen()` сами глотают сбой (fallback `—` и `false`).

## Findings

### [medium] `catch` неполно оборачивает ошибки и теряет стек

- Где: `loading_controller.dart` строки 37–40
- Что: `on Exception` бросает `Failure.unexpected(e)` без стека. `on Object` ловит `st`, но не использует его (warning анализатора). `Failure` не реализует `Exception`, поэтому попадает во второй `catch` и снова становится `UnexpectedFailure`. `Error` (`UnimplementedError`) тоже идёт во второй `catch`.
- Почему: UI и `AsyncError` должны стабильно видеть исходный `Failure` и стек для отладки. Сейчас оба `throw` создают новый объект со стеком блока `catch`.
- Решение:

```dart
} on Failure catch (failure, st) {
  Error.throwWithStackTrace(failure, st);
} on Object catch (e, st) {
  Error.throwWithStackTrace(Failure.unexpected(e), st);
}
```

- Статус: open (повтор с 15 и 21 декабря)

### [medium] Таймлайн стартует до возврата из `build()`

- Где: `loading_controller.dart` строка 33 — `unawaited(_runTimeline(isOnboardingSeen))` перед `return`
- Что: `_setPhase` / `_setDestination` пишут в `state` только если `state.value != null`. Пока `build()` не завершился, провайдер в `AsyncLoading`, обновление фазы отбрасывается.
- Почему: сейчас спасает пауза `startToMiddle` (500 мс). При нулевых таймингах в тесте первая фаза потеряется, splash останется на Start без `destination`. Ошибка внутри `_runTimeline` этим `try` не ловится: `unawaited` уходит в зону как необработанная.
- Решение: запускать таймлайн после публикации `AsyncData` (`scheduleMicrotask` / `Future(() => _runTimeline(...))`); внутри таймлайна ловить сбой и писать `AsyncError` с `Failure`.
- Статус: open

### [medium] `LoadingScreen` не собирается: ошибка контроллера до UI не доходит

- Где: `loading_screen.dart` строка 43 — `message: state.failure.displayMessage`
- Что: в `build` нет имени `state`; у `LoadingState` нет поля `failure`. `TAsyncValueWidget.errorWidget` — готовый виджет, объект ошибки в него не передаётся.
- Почему: `build()` контроллера кладёт `Failure` в `AsyncError`, а экран этот канал сейчас не читает. Analyzer: `Undefined name 'state'`.
- Решение: до `TAsyncValueWidget` разобрать `asyncState`: при `AsyncError` взять `error is Failure ? error.displayMessage : Failure.unexpected(error).displayMessage` и передать в `TErrorView`.
- Статус: open (смежно с фрагментом контроллера)

### [low] `try` почти не срабатывает на штатном чтении

- Где: `loading_controller.dart` строки 27–31; `_readAppVersion`; `OnboardingRepositoryImpl.isOnboardingSeen`
- Что: версия при любой ошибке возвращает `LoadingState.unknownVersion`. Флаг онбординга при ошибке чтения возвращает `false`. В `catch` попадает в основном сбой сборки графа провайдеров (`UnimplementedError`).
- Почему: `on Exception` для этого пути не нужен: `UnimplementedError` — `Error`. Политика soft-fail на splash согласована с контрактом repository; защитный `catch` всё равно должен покрывать `Object` одним способом.
- Статус: open (следствие пункта про `catch`)

### [low] Оформление фрагмента

- Где: строки 26, 32, 36, 39
- Что: пустые строки внутри `try`; хвостовые пробелы после `copyWith(...)`; двойной пробел перед `on Object`.
- Почему: `dart format` это снимет; на поведение не влияет.
- Статус: open

## Что в фрагменте сделано верно

- Версия читается до публикации state; splash не падает из‑за `PackageInfo` (это внутри `_readAppVersion`).
- Флаг онбординга берётся из `OnboardingRepository`, без Firebase в presentation.
- Успешный снимок: `LoadingState.initial` + уже прочитанный `onboardingSeen`.
- Намерение обернуть сбой в `Failure.unexpected` совпадает с правилом слоёв: UI ждёт `Failure`.
- `ref.read(onboardingRepositoryProvider)` уместен: repository `keepAlive`.

## Рекомендуемый `build()`

```dart
@override
FutureOr<LoadingState> build() async {
  try {
    final version = await _readAppVersion();
    final isOnboardingSeen =
        await ref.read(onboardingRepositoryProvider).isOnboardingSeen();

    final snapshot = LoadingState.initial(version: version)
        .copyWith(onboardingSeen: isOnboardingSeen);

    unawaited(Future(() => _runTimeline(isOnboardingSeen)));
    return snapshot;
  } on Failure catch (failure, st) {
    Error.throwWithStackTrace(failure, st);
  } on Object catch (e, st) {
    Error.throwWithStackTrace(Failure.unexpected(e), st);
  }
}
```

`Future(() => …)` здесь — отложенный старт после текущего кадра публикации state; если нужен старт строго после возврата из `build`, достаточно `scheduleMicrotask`.
