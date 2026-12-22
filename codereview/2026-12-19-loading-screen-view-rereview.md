# Повторное ревью: LoadingScreen + LoadingView

Дата: 2026-12-19  
Контекст: сверка после правок; предыдущие логи — `2026-12-19-loading-screen-view.md`, `2026-12-19-app-router-onboarding.md`  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_screen.dart`
- `lib/src/features/onboarding/presentation/loading/loading_view.dart`
- смежно: `lib/src/utils/router/app_router.dart`, `introduce_screen.dart`

Сверялись с `layer-presentation`, `go-router`, макетами Figma / design_kimi и `docs/architecture_echat.md` §5.1.

Analyzer (`dart analyze` по screen, view, router): **No issues found**. Живой splash на устройстве не запускался.

## Вердикт

Холодный старт по коду закрывается: роутер открывает `/loading`, smart вызывает `goNamed`, кадры Start/Middle/Done разведены, размеры знака и пузыря совпадают с макетом. Блокеров навигации и пустого Start больше нет.

Остаются устойчивость `listen` (фаза из замыкания, без `fireImmediately`), свёртка `AsyncError` в Start, ассеты без `TLogo` / `kEchatAssetPackage` на знаке и слогане, тема версии и `SafeArea`. Декомпозиция на отдельные файлы по-прежнему не нужна: приватные виджеты внутри view.

Дальше по потоку: `IntroduceScreen` — заглушка «Introduce».

## Статус findings с прошлого ревью

| Finding | Было | Сейчас |
| --- | --- | --- |
| `context.go(destination?.name)` | critical / open | **fixed** — `context.goNamed(destination.name)` + `context.mounted` |
| Маршруты `/loading` и `/introduce` | high / open | **fixed** — есть в `app_router.dart`, `initialLocation: '/loading'` |
| Start: `scale: 0` | high / open | **fixed** — scale `0.96` → `1`, opacity `0.38`, частичный grayscale |
| Размеры знака и слогана перепутаны | high / open | **fixed** — знак 88/120, пузырь 300/340, full ~118/141 |
| Компоновка Start сверху + версия на всех фазах | high / open | **fixed** — Start/Middle: `Center` без версии; Done: колонка |
| `listen` берёт `phase` из `build`, без `fireImmediately` | medium / open | **частично**: `mounted` есть; фаза всё ещё из замыкания; `fireImmediately` нет |
| `AsyncError` → Start | medium / open | **open** |
| Знак и слоган без `TLogo` / `packageName` | medium / open | **open** |
| Тема подписи версии | low / open | **open** |
| `mark()` и `_buildLogo` в state view | low / open | **open** |
| Нет `SafeArea` | low / open | **open** |
| Тест роутера ждал `/chats` | medium (лог роутера) | **fixed** в тесте; этот прогон тестов не повторялся |

## Что сделано верно

- Smart — `ConsumerWidget`; dumb без Riverpod и без `AppBreakpoint`.
- Phone vs wide: tablet и desktop получают одни размеры.
- `ref.listen` → `goNamed` по `AppRoute.name`; fallback `'/'` убран.
- Start/Middle: знак по центру, приглушённый видимый кадр, переход яркости 350 мс.
- Done: `TLogo.full`, пузырь 300/340, версия только на этом кадре.
- Частичное обесцвечивание матрицей `0.35` / `0.4` как в design_kimi.

## Findings

### [medium] `ref.listen` всё ещё смотрит `phase` из замыкания `build`

- Где: `loading_screen.dart` — `if (phase == LoadingPhase.done && readyToNavigate …)`
- Что: callback читает локальный `phase` последнего rebuild, не `next.value?.phase`. Нет `fireImmediately: true`.
- Почему: сейчас контроллер ставит `destination` через 800 мс после `done`, поэтому замыкание обычно уже с `done`. Если destination и phase придут одним снимком, listen может сработать со старым `phase` и больше не повториться.
- Решение: в callback только `next.value` (`phase`, `destination`, `readyToNavigate`); `fireImmediately: true`.
- Статус: open

### [medium] `AsyncError` контроллера скрыт под фазой Start

- Где: `loading_screen.dart` — `AsyncError() => LoadingPhase.start` и `'—'`
- Что: ошибка `build()` неотличима от загрузки. Правило слоёв: UI показывает `Failure.displayMessage` (+ retry).
- Почему: сейчас `build()` почти не бросает (soft-fail версии и prefs). При будущем Failure экран застынет на Start без retry и без навигации.
- Статус: open

### [medium] Знак Start/Middle и слоган без `TLogo` / `kEchatAssetPackage`

- Где: `loading_view.dart` — `VectorGraphic` + `AssetBytesLoader` без `packageName`
- Что: Done уже рисует `TLogo.full` (loader с пакетом). Знак и пузырь — сырые пути из `TImages`.
- Почему: Widgetbook (`ECHAT_ASSET_PACKAGE`) не найдёт знак и слоган, тогда как `TLogo` на Done найдёт. У знака нет `errorBuilder` как у `TLogo`.
- Решение: знак — `TLogo(variant: mark)`; слоган — loader с `kEchatAssetPackage`.
- Статус: open

### [low] Подпись версии: инверсия темы и размер

- Где: `loading_view.dart` — `Text('Версия $version')`
- Что: в тёмной теме берётся `TTextTheme.lightTextTheme`, в светлой — `darkTextTheme`; цвет перезаписывается. `titleLarge` — 18 / w600, в design_kimi версия 14 / w500. Макет кита: `Version 2.1.0`; в UI — `Версия …`.
- Почему: цвет сейчас держит `copyWith`; устойчивый источник — `Theme.of(context).textTheme.bodyMedium` и `colorScheme.secondary`.
- Статус: open

### [low] `mark()` и `_buildLogo` вместо приватных виджетов

- Где: `loading_view.dart`
- Что: локальная функция на каждый rebuild; `_buildLogo` возвращает `AnimatedScale`. Фазы Start и Done — два разных дерева в одном `build`.
- Почему: view уже ~128 строк; читать композицию проще через `_LoadingMark` / `_LoadingSlogan` / `_LoadingVersion` в том же файле.
- Статус: open

### [low] Нет `SafeArea`; Done без горизонтальных полей макета

- Где: `loading_view.dart` — Done `EdgeInsets.only(top: 60, bottom: 45)`
- Что: вырез и home indicator не учтены. design_kimi Done: `56 / 32 / 40`. Пузырь центрируется `spaceBetween`, а не `Expanded` + центр оставшегося места.
- Почему: на устройствах с вырезом логотип Done уедет под статус-бар; на узкой высоте `spaceBetween` близок к макету, но не совпадает с `.splash-done .hero`.
- Статус: open

### [low] `TLogo.full` задаётся шириной 118/141

- Где: `loading_screen.dart` — `widthLogoEchat`
- Что: макет задаёт высоту 40 / 48. При viewBox 465×158 ширина 118/141 даёт ту же высоту.
- Почему: визуально совпадает; prop `height` у `TLogo` ближе к контракту макета и не зависит от округления.
- Статус: open (не блокер)

### [info] Introduce после splash — заглушка

- Где: `introduce_screen.dart` — текст `Introduce`
- Что: `goNamed('introduce')` откроет заглушку. Карусель и запись `onboardingSeen` ещё впереди (roadmap §2.1).
- Статус: open (вне loading view)

## Декомпозиция

Отдельные файлы на SVG и копии под tablet/desktop не заводить. Пара screen/view остаётся.

1. **Smart**: callback `listen` только по `next.value` + `fireImmediately`; разбор `AsyncValue`; размеры — именованный набор (`markWidth`, `fullLogoHeight`, `sloganWidth`).
2. **Dumb**: две раскладки уже есть. Вынести `_LoadingMark`, `_LoadingSlogan`, `_LoadingVersion`. Done: `SafeArea` + `Expanded` вокруг пузыря.
3. Знак Start/Middle — через `TLogo.mark`.

Поток Loading → Login/Introduce по текущему коду рабочий; оставшиеся пункты — устойчивость, ассеты Widgetbook и полировка макета.
