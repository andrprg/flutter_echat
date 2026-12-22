# Повторное ревью: presentation/loading

Дата: 2026-12-21  
Контекст: полное ревью папки `lib/src/features/onboarding/presentation/loading/` как Flutter-эксперт. Предыдущие логи за сегодня: `2026-12-21-loading-screen-view-rereview.md`, `2026-12-21-loading-screen-async-error.md`.  
Файлы:

- `loading_controller.dart`
- `loading_screen.dart`
- `loading_view.dart`
- `loading_state.dart`
- `loading_timings.dart`
- смежно: `onboarding_repository.dart`, `t_logo.dart`, `t_error_view.dart`, `app_router.dart`, `docs/architecture_echat.md` §5.1, `docs/design_kimi/tokens.css`

Analyzer (`dart analyze` по папке loading): **No issues found**. IDE lints: замечаний нет. Живой splash на устройстве не запускался. Тестов на loading нет.

## Вердикт

Холодный старт по коду закрывается: `/loading`, фазы Start → Middle → Done, `goNamed` на Introduce или Login, smart/dumb разделены, флаг онбординга читается через repository. Блокеров навигации нет.

Открыты: свёртка `AsyncError` в кадр Start (при том что `TErrorView` уже есть), неполная обёртка ошибок в контроллере, таймлайн до возврата из `build()`, знак Start/Middle двумя слоями с просвечиванием SVG, ассеты без `TLogo` / `kEchatAssetPackage`, `PackageInfo` в presentation, отсутствие тестов. Полировка макета (`SafeArea`, тема версии, высота `TLogo.full`) без изменений с 19 декабря.

`loading_view.dart` с прошлого ревью экрана не менялся. В контроллере относительно логов 15 декабря: снова `Future.delayed` без отмены, версия берётся из `packageInfo.version`, `_setPhase` проверяет `ref.mounted`.

## Статус findings с прошлых логов

| Finding | Было | Сейчас |
| --- | --- | --- |
| `listen` берёт `phase` из замыкания `build` | medium | **fixed** — callback читает `next.value` |
| `fireImmediately` у `listen` | low / open | **open** |
| `AsyncError` → Start | medium / open | **open** — `TErrorView` есть, экран его не использует |
| Контроллер: `Exception` / повторная обёртка `Failure` | medium / open | **open** |
| Знак и слоган без `TLogo` / `packageName` | medium / open | **open** |
| Тема подписи версии | low / open | **open** |
| `mark()` и `_buildLogo` | low / open | **open** |
| Нет `SafeArea` | low / open | **open** |
| `TLogo.full` шириной 118/141 | low / open | **open** (не блокер) |
| `PackageInfo` soft-fail и `packageInfo.version` | low (15.12) | **fixed** |
| Delay без отмены | high/medium (15.12, был Timer) | **частично**: `ref.mounted` в сеттерах; `Future.delayed` не отменяется |
| Introduce — заглушка | info / open | **open** (вне папки loading) |
| `TErrorView` как dumb ошибки загрузки | medium | **fixed** как виджет; интеграция в `LoadingScreen` — open |

## Что сделано верно

- Smart — `ConsumerWidget`; dumb без Riverpod, без `AppBreakpoint`, без router.
- Один controller на все ширины; phone vs wide только размерами props (знак 88/120, пузырь 300/340).
- Навигация только в smart: `ref.listen` → `goNamed(destination.name)` + `context.mounted`.
- Callback навигации смотрит снимок `next.value`: `phase == done`, `readyToNavigate`, `destination != null`.
- Destination: `onboardingSeen ? login : introduce`.
- Prefs через `OnboardingRepository`; запись `onboardingSeen` Loading не делает.
- Soft-fail версии: splash не падает, fallback `—`.
- Start/Middle: знак по центру, scale `0.96` → `1`, opacity `0.38`, частичный grayscale `0.35` / `0.4`.
- Done: `TLogo.full`, пузырь, версия только на этом кадре.
- `LoadingTimings`: 500 / 600 / 800 мс, пауза после Done согласована с анимацией 350 мс.
- Слои presentation не тянут Firebase.

## Findings

### [medium] `AsyncError` контроллера скрыт под фазой Start

- Где: `loading_screen.dart` — `AsyncError() => LoadingPhase.start` и `'—'`
- Что: ошибка `build()` неотличима от загрузки. Сообщения и retry нет. `listen` при `next.value == null` просто выходит.
- Почему: правило слоёв — UI показывает `Failure.displayMessage` и `onRetry`. Сейчас экран застынет на Start без навигации. `TErrorView` и разбор в `2026-12-21-loading-screen-async-error.md` уже описаны, экран не подключён. Реальный путь в ошибку: `sharedPreferencesProvider` без override кидает `UnimplementedError` (в `main` override есть; в `test/widget_test.dart` — нет).
- Решение: в `build` сначала `watch` и `listen`; при `AsyncError` вернуть `Scaffold` + `TErrorView` с `Failure.displayMessage` и `ref.invalidate(loadingControllerProvider)`. Ветки `AsyncError` из `switch` убрать.
- Статус: open

### [medium] Контроллер: `Exception` и `Failure` обрабатываются неполно

- Где: `loading_controller.dart` — `on Exception` и `on Object`
- Что: `Exception` оборачивается в `Failure.unexpected` без стека. `Failure` не `Exception`, попадает в `on Object` и оборачивается повторно в `UnexpectedFailure`.
- Почему: UI должен стабильно видеть `error is Failure` и исходный тип. Стек нужен для отладки.
- Решение:

```dart
} on Failure catch (failure, st) {
  Error.throwWithStackTrace(failure, st);
} on Object catch (e, st) {
  Error.throwWithStackTrace(Failure.unexpected(e), st);
}
```

- Статус: open

### [medium] Таймлайн стартует до возврата из `build()`

- Где: `loading_controller.dart` — `unawaited(_runTimeline(...))` перед `return LoadingState...`
- Что: `_setPhase` / `_setDestination` пишут в `state` только если `state.value != null`. Пока `build()` не завершился, провайдер в `AsyncLoading`, `value == null`, обновление фазы молча отбрасывается.
- Почему: сейчас спасает пауза `startToMiddle` (500 мс). При нулевых таймингах в тесте или при будущей правке первая фаза потеряется, splash останется на Start без `destination`.
- Решение: запускать таймлайн после того, как состояние уже `AsyncData` — например `scheduleMicrotask` / `Future(() => _runTimeline(...))` после формирования снимка, либо выставлять фазы только когда `state.hasValue`.
- Статус: open

### [medium] Middle: два слоя знака, прозрачный SVG просвечивает приглушённый слой

- Где: `loading_view.dart` — `_buildLogo`, `Stack` из dim-слоя и `AnimatedOpacity`
- Что: на Middle нижний слой остаётся с opacity `0.38` и grayscale, сверху проявляется цветной знак. `logo_light.svg` / `logo_dark.svg` — заливка без непрозрачного фона (`viewBox` 174×158).
- Почему: в прозрачных областях SVG (вокруг пузырей и в отверстиях) на Middle виден приглушённый дубль. Макет design_kimi анимирует один `.mark-wrap`: opacity `.38` → `1`, grayscale снимается, scale `.96` → `1`.
- Решение: один `TLogo.mark`; анимировать opacity, шкалу и долю grayscale на одном слое.
- Статус: open

### [medium] Знак Start/Middle и слоган без `TLogo` / `kEchatAssetPackage`

- Где: `loading_view.dart` — `VectorGraphic` + `AssetBytesLoader` без `packageName`
- Что: Done рисует `TLogo.full` (loader с пакетом и `errorBuilder`). Знак и пузырь — сырые пути из `TImages`. Roadmap §2.1 и architecture §5.1 требуют `TLogo.mark` на Start/Middle.
- Почему: Widgetbook (`ECHAT_ASSET_PACKAGE`) не найдёт знак и слоган, тогда как `TLogo` на Done найдёт. У знака нет fallback как у `TLogo`.
- Решение: знак — `TLogo(variant: mark, width: widthLogo)`; слоган — `AssetBytesLoader(..., packageName: kEchatAssetPackage.isEmpty ? null : kEchatAssetPackage)` и свой `errorBuilder`.
- Статус: open

### [medium] `PackageInfo.fromPlatform()` вызывается из presentation

- Где: `loading_controller.dart` — `_readAppVersion`
- Что: контроллер напрямую зовёт platform plugin `package_info_plus`.
- Почему: правило слоёв — SDK и platform API живут в data / `utils`, presentation читает готовый контракт. Сейчас версию нельзя подменить в тесте контроллера без мока плагина.
- Решение: тонкий источник версии в `utils/device` или data (провайдер / repository), контроллер только читает строку. Soft-fail и fallback `—` сохранить.
- Статус: open

### [medium] Нет тестов на loading

- Где: `test/` — зеркала `test/src/features/onboarding/presentation/loading/` нет
- Что: не покрыты маппинг destination, фазы таймлайна, кадры view, `AsyncError` smart, размеры phone/wide.
- Почему: правило `testing` — путь теста зеркалит `lib/src/`. Регрессии вроде замыкания `listen` или инверсии destination уже случались.
- Решение: unit-тест контроллера (фейковый repository, короткие тайминги), widget-тест `LoadingView` по фазам, widget-тест `LoadingScreen` с override провайдера.
- Статус: open

### [low] `ref.listen` без `fireImmediately`

- Где: `loading_screen.dart`
- Что: callback вызывается только на последующих изменениях провайдера.
- Почему: на холодном старте `destination` появляется после таймлайна, listen успевает. Если экран пересоздадут при уже готовом `destination`, splash останется без перехода. Провайдер `autoDispose`: после ухода с экрана обычно пересоздаётся, но окно между кадрами остаётся.
- Решение: `fireImmediately: true`, решение только по `next.value`. Навигацию из первого кадра вызывать после `build` (`addPostFrameCallback`), иначе `goNamed` во время сборки.
- Статус: open

### [low] `Future.delayed` не отменяется при dispose

- Где: `loading_controller.dart` — `_wait`
- Что: при уходе с экрана таймер доигрывает; `_setPhase` выходит по `ref.mounted`.
- Почему: падения после dispose сейчас нет. Лишние таймеры живут до 500–800 мс; при быстром `invalidate` (retry) старый таймлайн может ещё тикать, пока новый уже стартовал — сеттеры смотрят `mounted` своего `ref`, чужой state не пишут, но это хрупко.
- Решение: `Timer` + `ref.onDispose(cancel)` или `CancelableOperation`; после каждого `await` проверять `ref.mounted` и выходить из `_runTimeline`.
- Статус: open

### [low] Подпись версии: инверсия темы и размер

- Где: `loading_view.dart` — `Text('Версия $version')`
- Что: в тёмной теме берётся `TTextTheme.lightTextTheme`, в светлой — `darkTextTheme`; цвет перезаписывается. `titleLarge` — 18 / w600, в design_kimi версия 14 / w500.
- Почему: цвет сейчас держит `copyWith`; устойчивый источник — `Theme.of(context).textTheme.bodyMedium` и цвет secondary макета.
- Статус: open

### [low] `mark()` и `_buildLogo` вместо приватных виджетов

- Где: `loading_view.dart`
- Что: локальная функция на каждый rebuild; `_buildLogo` возвращает `AnimatedScale`. Фазы Start и Done — два разных дерева в одном `build`.
- Почему: view ~128 строк; композицию проще читать через `_LoadingMark` / `_LoadingSlogan` / `_LoadingVersion` в том же файле.
- Статус: open

### [low] Нет `SafeArea`; Done без полей макета и без тени знака

- Где: `loading_view.dart` — Done `EdgeInsets.only(top: 60, bottom: 45)`; Start/Middle без `drop-shadow`
- Что: вырез и home indicator не учтены. design_kimi Done: padding `56 / 32 / 40`, пузырь в `.hero { flex: 1; place-items: center }`. У знака в макете есть `drop-shadow`.
- Почему: на устройствах с вырезом логотип Done уедет под статус-бар; `spaceBetween` на низкой высоте близок к макету, но не совпадает с `.splash-done .hero`.
- Статус: open

### [low] `TLogo.full` задаётся шириной 118/141

- Где: `loading_screen.dart` — `widthLogoEchat`
- Что: макет и architecture §5.1 задают высоту 40 / 48. При viewBox 465×158 ширина 118/141 даёт ту же высоту.
- Почему: визуально совпадает; prop `height` у `TLogo` ближе к контракту макета.
- Статус: open (не блокер)

### [low] Длительность анимации знака зашита во view

- Где: `loading_view.dart` — `Duration(milliseconds: 350)`; в `LoadingTimings` её нет
- Что: тайминги фаз живут в одном месте, длительность перехода Start → Middle — в другом.
- Почему: `middleToDone` = 600 мс должен покрывать анимацию 350 мс; при правке одного числа легко рассинхронизировать кадры.
- Решение: вынести `markReveal` в `LoadingTimings` или в константы view рядом с фазами.
- Статус: open

### [low] Dartdoc и сгенерированный `.g.dart` расходятся с кодом

- Где: `loading_controller.dart` — комментарий `_versionFallback`; `loading_controller.g.dart` — «читает build number»
- Что: fallback в коде — `LoadingState.unknownVersion`. Исходный dartdoc уже говорит «версию приложения», codegen не перегнан.
- Почему: следующий читатель ищет несуществующий `_versionFallback`; `.g.dart` вводит в заблуждение.
- Решение: поправить комментарий; `dart run build_runner build --delete-conflicting-outputs`.
- Статус: open

### [low] `LoadingState`: комментарий `onboardingSeen == null` не совпадает с публикацией state

- Где: `loading_state.dart`; `loading_controller.dart` — `LoadingState.initial` + `copyWith(onboardingSeen: ...)`
- Что: в UI после `build()` всегда приходит уже прочитанный флаг. `null` бывает только внутри `initial` до `copyWith`. Поле экраном не читается.
- Почему: контракт «ещё не читали» UI не наблюдает. Для навигации достаточно `destination`.
- Решение: либо не публиковать промежуточный `null` (сразу класть флаг в `initial`), либо убрать поле, если оно не нужно smart.
- Статус: open

### [low] Размеры splash — магические числа в smart

- Где: `loading_screen.dart` — `88`, `120`, `118`, `141`, `300`, `340`
- Что: пороги breakpoint вынесены, размеры логотипа и пузыря — литералы в `build`.
- Почему: architecture §5.1 фиксирует 88/120 и высоту 40/48; именованные константы проще сверять с макетом.
- Статус: open

### [info] Introduce после splash — заглушка

- Где: `introduce_screen.dart` — текст `Introduce`; `introduce_controller.dart` пустой
- Что: `goNamed('introduce')` откроет заглушку. Карусель и запись `onboardingSeen` ещё впереди (roadmap §2.1).
- Статус: open (вне loading)

### [info] Документация listen устарела относительно кода

- Где: `docs/loading-screen-listen.md`, `docs/loading-screen-build-steps.md`
- Что: тексты описывают callback, который читает `phase` из замыкания `build`. Текущий `loading_screen.dart` уже берёт `phase` из `next.value`.
- Почему: следующий разбор будет чинить уже закрытый дефект.
- Статус: open (документация, не код loading)

### [info] Auth redirect 2.7 ещё не перехватывает cold start

- Где: `app_router.dart` — нет `redirect`; после splash при `onboardingSeen` всегда `/login`
- Что: roadmap: после Done и флага — `/login`, далее guard сессии. Сейчас guard нет.
- Статус: accepted до фазы 2.7

## Декомпозиция

Отдельные файлы на SVG и копии под tablet/desktop не заводить. Пара screen/view остаётся. `loading_timings.dart` уместен.

1. **Smart**: ветка `AsyncError` + `TErrorView`; `listen` с `fireImmediately` и post-frame навигацией; размеры — именованный набор (`markWidth`, `fullLogoHeight`, `sloganWidth`).
2. **Controller**: единый `catch` с сохранением `Failure` и стека; таймлайн после публикации state; отмена delay; версия не из plugin в presentation.
3. **Dumb**: один знак (`TLogo.mark`) с анимацией opacity/grayscale/scale; слоган с `packageName`; `_LoadingMark` / `_LoadingSlogan` / `_LoadingVersion`; Done: `SafeArea` + `Expanded` вокруг пузыря.
4. **Тесты**: зеркало `test/src/features/onboarding/presentation/loading/`.

Поток Loading → Login/Introduce по текущему коду рабочий. Следующий практичный шаг — ошибка и retry на smart, затем знак через `TLogo.mark` без двойного слоя.
