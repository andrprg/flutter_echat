# Повторное ревью: presentation/loading

Дата: 2026-12-22  
Контекст: сверка после правок view, контроллера и smart. Предыдущий лог — `2026-12-21-loading-presentation-rereview-2.md`.  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_view.dart`
- `lib/src/features/onboarding/presentation/loading/loading_controller.dart`
- `lib/src/features/onboarding/presentation/loading/loading_screen.dart`
- `lib/src/features/onboarding/presentation/loading/loading_state.dart`
- `lib/src/features/onboarding/presentation/loading/loading_timings.dart`
- тесты: `test/src/features/onboarding/presentation/loading/`

Analyzer: `loading_view.dart:104` — warning `unused_element` (`_partialGrayscale`).  
Тесты контроллера: **12 passed**. Widget-тестов view/screen нет. Живой splash на устройстве не запускался.

## Вердикт

Smart и контроллер закрыли прошлые блокеры: `Scaffold`, кадр Start на `AsyncLoading`, ошибка + retry, таймлайн после публикации `AsyncData`. Unit-тесты контроллера зелёные.

Блокер сейчас во view: на Middle `AnimatedOpacity` ставит opacity `0`, знак пропадает. Плюс с Start сняли grayscale, `_partialGrayscale` мёртвый. Навигация по фазам в контроллере жива, кадр Middle по макету сломан.

## Статус findings с `2026-12-21-loading-presentation-rereview-2`

| Finding | Было | Сейчас |
| --- | --- | --- |
| Нет `Scaffold` | high / open | **fixed** |
| Нет `loadingWidget` | high / open | **fixed** — Start и `'—'` |
| Таймлайн до возврата из `build()` | medium / open | **fixed** — `Future(() => _runTimeline(...))` |
| Middle: два слоя знака | medium / open | **регрессия** — один слой, но opacity Middle = `0` |
| Знак и слоган без `TLogo` / `packageName` | medium / open | **open** |
| `PackageInfo` в presentation | medium / open | **open** (есть тест fallback) |
| Нет тестов на loading | medium / open | **частично** — unit контроллера есть; view/screen нет |
| Два `TAsyncValueWidget` | medium / open | **fixed** — остался `t_async_value_widget.dart` |
| `listen` без `fireImmediately` | low / open | **open** |
| `Future.delayed` без отмены | low / open | **open** (dispose-тест зону не роняет) |
| Тема версии, `SafeArea`, высота `TLogo.full` | low / open | **open** |
| Dartdoc `_versionFallback`, `.g.dart` «build number» | low / open | **open** |
| Introduce — заглушка | info / open | **open** (вне папки) |

## Что сделано верно

- `LoadingScreen`: `Scaffold` + `TAsyncValueWidget`; loading → `LoadingView` фазы Start.
- Ошибка: `Failure.displayMessage` / `Failure.unexpected`, retry `invalidate`.
- Размеры phone/wide считаются один раз и идут в `data` и `loadingWidget`.
- Контроллер: исходный `Failure` и стек; таймлайн через `Future(() => …)` после `return` снимка.
- Destination: `seen ? login : introduce`.
- Тесты: Start, версия, Failure без повторной обёртки, таймлайн, invalidate, dispose, fallback `PackageInfo`.

## Findings

### [critical] На Middle знак исчезает: opacity `0` вместо `1`

- Где: `loading_view.dart` — `_buildLogo`, `opacity: revealed ? 0 : 0.38`; `revealed = phase == LoadingPhase.middle`
- Что: Start → opacity `0.38` (знак виден приглушённо). Middle → opacity `0` (знак полностью прозрачный). Scale при этом `0.96` → `1`.
- Почему: макет Middle — тот же знак в полной яркости (`opacity: 1`). Сейчас между Start и Done ~600 мс пустой центр. Переход Start→Middle анимирует исчезновение, а не проявление.
- Решение: `opacity: revealed ? 1 : 0.38`. На Start оставить grayscale, как в design_kimi.
- Статус: open

### [medium] Start без частичного grayscale; `_partialGrayscale` не используется

- Где: `loading_view.dart` — `_buildLogo` без `ColorFiltered`; функция `_partialGrayscale` внизу файла
- Что: analyzer: `unused_element`. Start больше не обесцвечивается на `0.35` / `0.4`. Параметр `isDarkMode` у `_buildLogo` не читается.
- Почему: design_kimi Start: opacity `.38` + grayscale. Мёртвый код и warning анализатора.
- Решение: вернуть `ColorFiltered` на один слой знака; на Middle `amount` → `0`. Либо удалить неиспользуемую функцию, если grayscale сознательно снят — это расхождение с макетом.
- Статус: open

### [medium] Знак Start/Middle и слоган без `TLogo` / `kEchatAssetPackage`

- Где: `loading_view.dart` — `VectorGraphic` + `AssetBytesLoader` без `packageName`
- Что: Done использует `TLogo.full`. Знак и пузырь — сырые пути из `TImages`.
- Почему: Widgetbook (`ECHAT_ASSET_PACKAGE`) не найдёт знак и слоган. Нет `errorBuilder` как у `TLogo`. Roadmap: Start/Middle — `TLogo.mark`.
- Статус: open

### [medium] `PackageInfo.fromPlatform()` вызывается из presentation

- Где: `loading_controller.dart` — `_readAppVersion`
- Что: platform plugin в контроллере. Тесты мокают plugin, слой не изменился.
- Почему: SDK / platform API — data или `utils`.
- Статус: open

### [medium] Нет widget-тестов `LoadingView` / `LoadingScreen`

- Где: `test/src/features/onboarding/presentation/loading/` — только controller
- Что: инверсия opacity на Middle и пустой кадр загрузки анализатор и unit-тесты контроллера не ловят.
- Почему: правило `testing` — зеркало путей; UI-контракт фаз проверяется widget-тестом.
- Решение: тест view: Start opacity ~0.38, Middle opacity 1, Done — полный логотип и версия. Тест screen: loading / error / retry.
- Статус: open

### [low] `ref.listen` без `fireImmediately`

- Где: `loading_screen.dart`
- Что: callback только на следующее изменение провайдера.
- Почему: remount при уже готовом `destination` может оставить splash. С `fireImmediately` навигацию вызывать после кадра.
- Статус: open

### [low] `Future.delayed` не отменяется при dispose

- Где: `loading_controller.dart` — `_wait`
- Что: таймер доигрывает; `_setPhase` выходит по `ref.mounted`. Тест «dispose во время таймлайна» проходит.
- Почему: падения нет; хвост таймеров и хрупкость при следующем обращении к `ref` после `await`.
- Статус: open

### [low] Подпись версии: инверсия темы и размер

- Где: `loading_view.dart` — `Text('Версия $version')`
- Что: тёмная тема берёт `lightTextTheme`, светлая — `darkTextTheme`; `titleLarge` 18 вместо 14 / w500 макета.
- Статус: open

### [low] `mark()` и `_buildLogo` вместо приватных виджетов

- Где: `loading_view.dart`
- Что: локальная функция на каждый rebuild; `_buildLogo` возвращает `AnimatedScale`.
- Статус: open

### [low] Нет `SafeArea`; Done без полей макета

- Где: `loading_view.dart` — padding `top: 60, bottom: 45`
- Что: вырез и home indicator не учтены. design_kimi Done: `56 / 32 / 40`.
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
- Что: fallback в коде — `LoadingState.unknownVersion`.
- Статус: open

### [low] `errorWidget` собирается через `asyncState.error` вне ошибки

- Где: `loading_screen.dart` — `switch (asyncState.error)` с веткой `null => null`
- Статус: open (не блокер)

### [info] Introduce после splash — заглушка

- Где: `introduce_screen.dart`
- Статус: open (вне loading)

### [info] Документация listen устарела

- Где: `docs/loading-screen-listen.md`, `docs/loading-screen-build-steps.md`
- Статус: open (документация)

## Что проверить после правки view

1. Start: знак виден, opacity ~0.38, grayscale как в макете.
2. Middle: знак в полной яркости, opacity 1, без исчезновения.
3. Done: полный логотип, слоган, версия.
4. Analyzer по `loading_view.dart` без `unused_element`.

Следующий шаг: в `_buildLogo` заменить `revealed ? 0 : 0.38` на `revealed ? 1 : 0.38` и вернуть grayscale на Start. Без этого кадр Middle пустой.
