# Повторное ревью: presentation/loading (№2)

Дата: 2026-12-21  
Контекст: сверка после правок `LoadingScreen` и `LoadingController`. Предыдущий лог — `2026-12-21-loading-presentation-rereview.md`.  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_screen.dart`
- `lib/src/features/onboarding/presentation/loading/loading_controller.dart`
- `lib/src/features/onboarding/presentation/loading/loading_view.dart` (без изменений)
- `lib/src/features/onboarding/presentation/loading/loading_state.dart` (без изменений)
- `lib/src/features/onboarding/presentation/loading/loading_timings.dart` (без изменений)
- смежно: `t_async_value_widget.dart`, `async_value_widget.dart`, `t_error_view.dart`, `t_button_widget.dart`

Analyzer (`dart analyze` по loading и обоим async-виджетам): **No issues found**. IDE lints: замечаний нет. Живой splash на устройстве не запускался.

## Вердикт

Ошибку загрузки экран теперь показывает: `TErrorView`, `Failure.displayMessage`, retry через `invalidate`. Контроллер сохраняет исходный `Failure` и стек. Это закрывает два средних пункта прошлого ревью.

Появились два блокера smart: с экрана снят `Scaffold`, а `TAsyncValueWidget` без `loadingWidget` на `AsyncLoading` рисует пустой `SizedBox.shrink`. Холодный старт сначала пустой кадр; retry и ошибка без `Material` ломают `TButtonWidget`. `loading_view.dart` не менялся — полировка макета и двойной слой знака открыты.

## Статус findings с `2026-12-21-loading-presentation-rereview`

| Finding | Было | Сейчас |
| --- | --- | --- |
| `AsyncError` скрыт под Start | medium / open | **fixed** — `TAsyncValueWidget` + `TErrorView` + `invalidate` |
| Контроллер: `Exception` / повторная обёртка `Failure` | medium / open | **fixed** — `catch` + `error is Failure` + `Error.throwWithStackTrace` |
| Таймлайн до возврата из `build()` | medium / open | **open** |
| Middle: два слоя знака | medium / open | **open** |
| Знак и слоган без `TLogo` / `packageName` | medium / open | **open** |
| `PackageInfo` в presentation | medium / open | **open** |
| Нет тестов на loading | medium / open | **open** |
| `listen` без `fireImmediately` | low / open | **open** |
| `Future.delayed` без отмены | low / open | **open** |
| Тема версии, `SafeArea`, высота `TLogo.full` | low / open | **open** |
| Dartdoc `_versionFallback`, `.g.dart` «build number» | low / open | **open** |
| Introduce — заглушка | info / open | **open** (вне папки) |

## Что сделано верно

- `ref.listen` по-прежнему до сборки UI; callback читает `next.value`.
- Ошибка: `failure.displayMessage`; сырой объект → `Failure.unexpected(error).displayMessage`.
- Retry: `ref.invalidate(loadingControllerProvider)` — контроллер пересоздаётся, таймлайн стартует снова.
- Dumb `LoadingView` по-прежнему без Riverpod.
- Контроллер больше не глотает стек и не оборачивает `Failure` второй раз.

## Findings

### [high] `LoadingScreen` больше не оборачивает дерево в `Scaffold`

- Где: `loading_screen.dart` — `return TAsyncValueWidget<LoadingState>(...)`
- Что: раньше был `Scaffold(body: LoadingView(...))`. Сейчас корень маршрута — `TAsyncValueWidget`. `LoadingView` и `TErrorView` сами `Scaffold` не ставят.
- Почему: у маршрута нет фона темы (`scaffoldBackgroundColor`). `TErrorView` внутри зовёт `TButtonWidget` → `ElevatedButton`, которому нужен предок `Material`. На ошибке будет «No Material widget found». Для splash пропадает каркас экрана.
- Решение: вернуть `Scaffold(body: TAsyncValueWidget(...))` вокруг всех веток: loading, data, error.
- Статус: open

### [high] На `AsyncLoading` пустой экран: нет `loadingWidget`

- Где: `loading_screen.dart` — `TAsyncValueWidget` без `loadingWidget`; `t_async_value_widget.dart` — `loading: () => loadingWidget ?? SizedBox.shrink()`
- Что: пока контроллер читает версию и prefs, провайдер в `AsyncLoading`. Раньше smart подставлял `LoadingPhase.start` и `'—'`. Сейчас кадр пустой. После retry (`invalidate`) снова `AsyncLoading` без прошлого data — снова пусто.
- Почему: холодный старт должен сразу показать приглушённый знак (roadmap §2.1, кадр Start). Пустой кадр — регрессия относительно прошлого `LoadingScreen`. Пример в dartdoc `async_value_widget.dart` как раз передаёт `loadingWidget: LoadingView(phase: LoadingPhase.start, ...)`.
- Решение: передать `loadingWidget` с `LoadingView` фазы Start и теми же размерами, что у `data`.
- Статус: open

### [medium] Таймлайн стартует до возврата из `build()`

- Где: `loading_controller.dart` — `unawaited(_runTimeline(...))` перед `return`
- Что: `_setPhase` выходит, если `state.value == null`. Пока `build()` не завершён, фаза не запишется.
- Почему: сейчас спасает пауза 500 мс. При нулевых таймингах первая фаза потеряется.
- Статус: open

### [medium] Middle: два слоя знака, прозрачный SVG просвечивает

- Где: `loading_view.dart` — `_buildLogo`, `Stack`
- Что: на Middle нижний слой остаётся opacity `0.38`; SVG без непрозрачного фона.
- Почему: в прозрачных областях виден приглушённый дубль. Макет анимирует один знак.
- Статус: open

### [medium] Знак Start/Middle и слоган без `TLogo` / `kEchatAssetPackage`

- Где: `loading_view.dart` — `VectorGraphic` + `AssetBytesLoader` без `packageName`
- Что: Done использует `TLogo.full`. Знак и пузырь — сырые пути.
- Почему: Widgetbook не найдёт ассеты; нет `errorBuilder` как у `TLogo`.
- Статус: open

### [medium] `PackageInfo.fromPlatform()` вызывается из presentation

- Где: `loading_controller.dart` — `_readAppVersion`
- Что: platform plugin в контроллере.
- Почему: слои — SDK в data / `utils`; тест контроллера иначе требует мок плагина.
- Статус: open

### [medium] Нет тестов на loading

- Где: `test/src/features/onboarding/` нет
- Что: нет покрытия фаз, destination, `AsyncError`, пустого loading-кадра.
- Почему: правило `testing` — зеркало путей. Регрессия без `Scaffold` / `loadingWidget` как раз не поймана анализатором.
- Статус: open

### [medium] Два файла с классом `TAsyncValueWidget`

- Где: `lib/src/shared/widgets/t_async_value_widget.dart` и `async_value_widget.dart`
- Что: оба объявляют `class TAsyncValueWidget`. Экран импортирует `t_async_value_widget.dart` (без dartdoc). Документированная версия лежит в `async_value_widget.dart` без префикса `t_`.
- Почему: правило `file-naming` — shared-виджет `T*` живёт в `t_*.dart`. Два одинаковых класса нельзя импортировать вместе. Расхождение реализаций легко не заметить.
- Решение: оставить один файл `t_async_value_widget.dart` с dartdoc из `async_value_widget.dart`; второй удалить.
- Статус: open (смежно со smart loading)

### [low] `ref.listen` без `fireImmediately`

- Где: `loading_screen.dart`
- Что: callback только на следующее изменение.
- Почему: remount при уже готовом `destination` может не увести со splash. С `fireImmediately` навигацию вызывать после кадра.
- Статус: open

### [low] `Future.delayed` не отменяется при dispose

- Где: `loading_controller.dart` — `_wait`
- Что: таймер доигрывает; сеттеры проверяют `ref.mounted`.
- Статус: open

### [low] Подпись версии: инверсия темы и размер

- Где: `loading_view.dart`
- Что: тёмная тема берёт `lightTextTheme`, светлая — `darkTextTheme`; `titleLarge` 18 вместо 14 / w500.
- Статус: open

### [low] `mark()` и `_buildLogo` вместо приватных виджетов

- Где: `loading_view.dart`
- Статус: open

### [low] Нет `SafeArea`; Done без полей макета

- Где: `loading_view.dart` — padding `top: 60, bottom: 45`
- Статус: open

### [low] `TLogo.full` задаётся шириной 118/141

- Где: `loading_screen.dart` — `widthLogoEchat`
- Что: макет задаёт высоту 40 / 48.
- Статус: open (не блокер)

### [low] Длительность анимации знака зашита во view

- Где: `loading_view.dart` — 350 мс; в `LoadingTimings` нет
- Статус: open

### [low] Dartdoc `_versionFallback` и устаревший `.g.dart`

- Где: `loading_controller.dart` строка 41; `loading_controller.g.dart` — «читает build number»
- Что: fallback в коде — `LoadingState.unknownVersion`. Catch в контроллере уже новый, codegen dartdoc не обновлён.
- Статус: open

### [low] `errorWidget` собирается через `asyncState.error` даже вне ошибки

- Где: `loading_screen.dart` — `errorWidget: switch (asyncState.error)`
- Что: на `AsyncData` / `AsyncLoading` в `errorWidget` уходит `null` (`null => null`). На ошибке виджет строится в том же `build`, что и `watch`.
- Почему: работает, но ветка `null => null` нужна только потому, что `error` читают всегда. Яснее: `if (asyncState case AsyncError(:final error))` и готовый `TErrorView`, иначе `null`.
- Статус: open (не блокер, если `Scaffold` и `loadingWidget` уже на месте)

### [info] Introduce после splash — заглушка

- Где: `introduce_screen.dart`
- Статус: open (вне loading)

### [info] Документация listen устарела

- Где: `docs/loading-screen-listen.md`, `docs/loading-screen-build-steps.md`
- Статус: open (документация)

## Что проверить после правки smart

1. Холодный старт: сразу Start (приглушённый знак), не пустой кадр.
2. Обычный путь: Start → Middle → Done → Introduce/Login.
3. Ошибка `build()`: фон темы, текст `Failure.displayMessage`, кнопка «Повторить» без исключения Material.
4. «Повторить»: снова Start, затем обычный таймлайн.

Следующий шаг: вернуть `Scaffold` и передать `loadingWidget` с кадром Start. Без этого текущая обработка ошибки на устройстве неполная.
