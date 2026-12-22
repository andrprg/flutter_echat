# Экспертное ревью: presentation/loading

Дата: 2026-12-22  
Контекст: полное ревью папки `lib/src/features/onboarding/presentation/loading` после правок view, контроллера и smart. Предыдущий лог — `2026-12-22-loading-presentation-rereview.md`.  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_view.dart`
- `lib/src/features/onboarding/presentation/loading/loading_controller.dart`
- `lib/src/features/onboarding/presentation/loading/loading_screen.dart`
- `lib/src/features/onboarding/presentation/loading/loading_state.dart`
- `lib/src/features/onboarding/presentation/loading/loading_timings.dart`
- тесты: `test/src/features/onboarding/presentation/loading/`
- смежно: `version_provider.dart`, `t_logo.dart`, `t_async_value_widget.dart`, `onboarding_repository.dart`

Analyzer (`dart analyze` по loading и тестам): **No issues found**.  
Тесты: **25 passed** (controller + view + screen). Живой splash на устройстве не запускался.

## Вердикт

Каркас экрана собран правильно: smart / dumb / один контроллер, `Scaffold`, кадр Start на `AsyncLoading`, ошибка + retry, таймлайн после публикации Start, навигация Introduce/Login по флагу. Кадр Middle больше не пропадает: opacity `1`, grayscale на Start, знак через `TLogo.mark`.

Главный оставшийся функциональный баг — версия на Done. Контроллер берёт только текущий `.value` у autoDispose `versionProvider` и не ждёт `PackageInfo`. На холодном старте провайдер ещё в `AsyncLoading`, снимок фиксирует `'—'`, подписки нет. На устройстве подпись почти всегда будет `Версия —`. Тесты это не ловят: они подменяют уже готовый `AsyncData('1.2.3')`, а fallback `'—'` закреплён как ожидаемое поведение.

## Статус findings с `2026-12-22-loading-presentation-rereview`

| Finding | Было | Сейчас |
| --- | --- | --- |
| Middle: opacity `0`, знак исчезает | critical / open | **fixed** — `revealed ? 1 : 0.38` |
| Start без grayscale; `_partialGrayscale` мёртвый | medium / open | **fixed** — `ColorFiltered` на Start, на Middle `amount` → `0` |
| Знак Start/Middle без `TLogo` | medium / open | **fixed** — `TLogo.mark`; слоган по-прежнему сырой `VectorGraphic`, но с `packageName` и `errorBuilder` |
| `PackageInfo` в presentation | medium / open | **fixed** — чтение через `versionProvider` |
| Нет widget-тестов view/screen | medium / open | **fixed** — есть `loading_view_test.dart` и `loading_screen_test.dart` |
| `listen` без `fireImmediately` | low / open | **open** (callback уже читает `next.value`, не замыкание `build`) |
| `Future.delayed` без отмены | low / open | **open** |
| Тема версии, `SafeArea`, высота `TLogo.full` | low / open | **open** |
| Dartdoc `_versionFallback`, `.g.dart` «build number» | low / open | **fixed** — dartdoc совпадает с кодом |
| Introduce — заглушка | info / open | **open** (вне папки) |
| Версия: `ref.read(...).value` без ожидания | medium / open (dartdoc-ревью) | **open**, на холодном старте это уже баг Done |

## Что сделано верно

- `LoadingView` без Riverpod; размеры приходят props из smart.
- `LoadingScreen`: `Scaffold` + `TAsyncValueWidget`; loading → Start и `'—'`; ошибка → `TErrorView` и `invalidate`.
- Breakpoint только через `appBreakpointProvider`; phone 88/118/300, wide 120/141/340.
- Контроллер: `@riverpod` `AsyncNotifier`, исходный `Failure` и стек, таймлайн через `Future(() => _runTimeline(...))`.
- Destination: `seen ? login : introduce`. Loading флаг не пишет.
- Фазы Start → Middle → Done и пауза `doneHold` перед маршрутом.
- `ref.listen` решает по `next.value` (`phase`, `readyToNavigate`, `destination`).
- Слои: prefs через `OnboardingRepository`, версия через `utils/device`.
- Тесты покрывают таймлайн, destination, retry, кадры Start/Middle/Done, размеры phone/tablet.

## Findings

### [high] На холодном старте версия почти всегда `'—'`

- Где: `loading_controller.dart` строка 33 — `ref.read(versionProvider).value ?? LoadingState.unknownVersion`; `version_provider.dart` — autoDispose `Future`; в `main.dart` провайдер не прогревается
- Что: `build()` читает версию синхронно в момент первого обращения. `PackageInfo.fromPlatform()` ещё не завершён, `.value == null`, в снимок кладётся `'—'`. Дальше `await isOnboardingSeen()`, но версию уже не перечитывают и не слушают. `versionProvider` никто не `watch`, после `read` autoDispose может снять его.
- Почему: Done по макету и roadmap показывает `Version …` из pubspec. Сейчас на устройстве будет `Версия —`. Тест контроллера «версия ещё не готова — unknownVersion» и override `AsyncData` в screen-тестах закрепляют fallback и не проверяют реальный холодный старт. Документация `docs/loading-screen-build-steps.md` шаг 2 пишет «реальная версия».
- Решение: в `build()` дождаться версии: `await ref.watch(versionProvider.future)` (при ошибке — `unknownVersion`). Имеет смысл `@Riverpod(keepAlive: true)` у `versionProvider`: marketing version не меняется за жизнь процесса. Тест: без готового override контроллер после `future` отдаёт `'1.2.3'`, а не `'—'`.
- Статус: open

### [medium] Тесты версии не моделируют холодный старт

- Где: `loading_controller_test.dart` — `_container` по умолчанию `AsyncData('1.2.3')`; `loading_screen_test.dart` — тот же override
- Что: успешный путь всегда видит уже готовую версию. Отдельные тесты проверяют только fallback.
- Почему: регрессия «на сплэше всегда тире» проходит зелёным прогоном.
- Решение: один тест с настоящим `versionProvider` (мок `PackageInfo`) или с `Future`, который завершается после подписки; ожидание — реальная строка версии на Start/Done.
- Статус: open

### [low] `ref.listen` без `fireImmediately`

- Где: `loading_screen.dart` строки 26–37
- Что: callback вызывается только на следующее изменение. Фаза и маршрут уже берутся из `next`, устаревшее замыкание `build` больше не используется.
- Почему: если виджет подпишется, когда `destination` уже выставлен, перехода не будет. На текущем autoDispose и полном таймлайне cold start это редкий край. С `fireImmediately: true` навигацию лучше ставить после кадра (`addPostFrameCallback`), иначе `goNamed` попадёт в фазу `build`.
- Статус: open

### [low] `Future.delayed` не отменяется при dispose

- Где: `loading_controller.dart` — `_wait`; `_runTimeline` после `await` не выходит сразу, полагается на `_setPhase` / `_setDestination`
- Что: таймер доигрывает; сеттеры проверяют `ref.mounted`. Тест «dispose во время таймлайна» проходит. Screen-тесты вынуждены доигрывать таймлайн до конца (`pumpTimeline`).
- Почему: падения нет; хвост таймеров и лишние `await` после ухода с экрана.
- Решение: `ref.onDispose` + `Timer`/`CancelableOperation`, после каждого `await` проверять `ref.mounted` и выходить из `_runTimeline`.
- Статус: open

### [low] Подпись версии: чужая тема и размер 18 вместо 14

- Где: `loading_view.dart` строки 67–76
- Что: тёмная тема берёт `TTextTheme.lightTextTheme`, светлая — `darkTextTheme`; затем цвет перебивается `lightBlue500` / `blue500`. `titleLarge` — 18 / w600, `copyWith` ставит w500. Макет design_kimi: `font-size: 14px; font-weight: 500`.
- Почему: цвет сейчас случайно верный из-за `copyWith`, но стиль завязан на инверсию тем. Кегль крупнее макета.
- Решение: `Theme.of(context).textTheme.bodyMedium` (14) или отдельный токен; цвет `colorScheme.secondary` / `TColors.blue500` и `lightBlue500` по яркости.
- Статус: open

### [low] Нет `SafeArea`; поля Done не как в макете

- Где: `loading_view.dart` — `Padding(top: 60, bottom: 45)` без горизонтали
- Что: вырез и home indicator не учтены. design_kimi Done: `padding: 56px 32px 40px`. Start/Middle в макете с `padding: 48px`.
- Статус: open

### [low] `TLogo.full` задаётся шириной 118/141

- Где: `loading_screen.dart` — `widthLogoEchat`
- Что: roadmap и design_kimi задают высоту phone **40** / wide **48**.
- Статус: open (не блокер)

### [low] Анимация Start→Middle неполная относительно design_kimi

- Где: `loading_view.dart` — `_buildLogo`; `tokens.css` `.splash-mark .mark-wrap`
- Что: opacity и scale анимируются 350 мс. Grayscale переключается сразу (`ColorFiltered` без tween). В CSS `filter` тоже 0.35 с. Drop-shadow знака в Flutter нет.
- Почему: Middle появляется рывком по цвету; тень макета отсутствует.
- Решение: анимировать `amount` grayscale вместе с opacity; тень — по желанию, не блокер.
- Статус: open

### [low] Длительность анимации знака зашита во view

- Где: `loading_view.dart` — `Duration(milliseconds: 350)`; в `LoadingTimings` только паузы фаз
- Статус: open

### [low] `mark()` и `_buildLogo` вместо приватных виджетов

- Где: `loading_view.dart` строки 34, 85–108
- Что: локальная функция на каждый rebuild; `_buildLogo` возвращает `AnimatedScale`. Для дерева Flutter естественнее маленькие `StatelessWidget`.
- Статус: open

### [low] `errorWidget` собирается через `asyncState.error` вне ошибки

- Где: `loading_screen.dart` строки 56–66
- Что: на data/loading в `errorWidget` уходит `null`. Работает; яснее `if (asyncState case AsyncError(:final error))`.
- Статус: open (не блокер)

### [low] После `await` в `build()` нет проверки `ref.mounted`

- Где: `loading_controller.dart` строки 34–38
- Что: если провайдер сняли во время `isOnboardingSeen()`, после `await` всё равно планируется `_runTimeline`. Сеттеры потом выйдут по `mounted`.
- Почему: лишний таймер на уже мёртвом контроллере; рядом с пунктом про неотменяемый `delayed`.
- Статус: open

### [info] Dartdoc `LoadingState`: «datasource вернёт false»

- Где: `loading_state.dart` строки 25–26
- Что: soft-fail делает `OnboardingRepositoryImpl`, datasource отдаёт `Either`. На поведение не влияет.
- Статус: open

### [info] Документация listen и шагов build устарела

- Где: `docs/loading-screen-listen.md`, `docs/loading-screen-build-steps.md`
- Что: listen описан через локальный `phase` из замыкания `build`; в коде уже `next.value`. Шаг 2 обещает реальную версию.
- Статус: open (документация)

### [info] Introduce после splash — заглушка

- Где: `introduce_screen.dart`
- Статус: open (вне loading)

### [info] Слоган в SVG на английском

- Где: `assets/images/slogan_bubble_*.svg`; Figma тоже «Stay Connected / Stay Chatting»; roadmap — «Оставайтесь на связи / Общайтесь в E-Chat»
- Что: view рисует ассет как есть. Расхождение roadmap и макета, не баг вёрстки.
- Статус: open (вне логики loading)

## Что проверить после правки версии

1. Холодный старт без override: на Done видна marketing version из `PackageInfo`, не `'—'`.
2. Сбой `PackageInfo`: splash не падает, подпись `'—'`, таймлайн и навигация идут.
3. Start: знак виден, opacity ~0.38, grayscale.
4. Middle: знак в полной яркости, opacity 1.
5. Done: полный логотип, слоган, версия; затем Introduce или Login.
6. Ошибка `build()`: `TErrorView`, «Повторить» снова запускает Start.

Следующий шаг: в `LoadingController.build()` дождаться `versionProvider.future` и не фиксировать снимок версии по неготовому `.value`. Без этого кадр Done на устройстве показывает неверную версию.
