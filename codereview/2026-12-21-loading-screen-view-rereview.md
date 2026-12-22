# Повторное ревью: LoadingScreen + LoadingView

Дата: 2026-12-21  
Контекст: сверка после правок; предыдущий лог — `2026-12-19-loading-screen-view-rereview.md`  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_screen.dart`
- `lib/src/features/onboarding/presentation/loading/loading_view.dart`
- смежно: `app_router.dart`, `introduce_screen.dart`

Сверялись с `layer-presentation`, `go-router`, макетами Figma / design_kimi и `docs/architecture_echat.md` §5.1.

Analyzer (`dart analyze` по screen и view): **No issues found**. IDE lints: замечаний нет. Живой splash на устройстве не запускался.

## Вердикт

Холодный старт по коду по-прежнему закрывается: `/loading`, `goNamed`, кадры Start/Middle/Done и размеры макета на месте. С прошлого ревью smart больше не берёт фазу навигации из замыкания `build`: callback читает `next.value`.

Блокеров нет. Открыты устойчивость `listen` без `fireImmediately`, свёртка `AsyncError` в Start, ассеты знака и слогана без `TLogo` / `kEchatAssetPackage`, тема версии, `SafeArea` и приватные виджеты во view. `loading_view.dart` с 19 декабря не менялся.

Дальше по потоку: `IntroduceScreen` — заглушка «Introduce».

## Статус findings с `2026-12-19-loading-screen-view-rereview`

| Finding | Было | Сейчас |
| --- | --- | --- |
| `listen` берёт `phase` из замыкания `build` | medium / open | **fixed** — `LoadingState(:phase, :readyToNavigate, :destination) = state` из `next.value` |
| `fireImmediately` у `listen` | в том же пункте | **open** (отдельный low ниже) |
| `AsyncError` → Start | medium / open | **open** |
| Знак и слоган без `TLogo` / `packageName` | medium / open | **open** |
| Тема подписи версии | low / open | **open** |
| `mark()` и `_buildLogo` | low / open | **open** |
| Нет `SafeArea` | low / open | **open** |
| `TLogo.full` шириной 118/141 | low / open | **open** (не блокер) |
| Introduce — заглушка | info / open | **open** |

Ранее закрытые пункты (`goNamed`, маршруты, кадр Start, размеры, компоновка) остаются закрытыми.

## Что сделано верно

- Smart — `ConsumerWidget`; dumb без Riverpod и без `AppBreakpoint`.
- Phone vs wide: tablet и desktop получают одни размеры (знак 88/120, пузырь 300/340).
- `ref.listen` → `goNamed(destination.name)` + `context.mounted`.
- Навигация смотрит снимок `next.value`: `phase == done`, `readyToNavigate`, `destination != null`.
- Start/Middle: знак по центру, scale `0.96` → `1`, opacity `0.38`, частичный grayscale.
- Done: `TLogo.full`, пузырь, версия только на этом кадре.

## Findings

### [medium] `AsyncError` контроллера скрыт под фазой Start

- Где: `loading_screen.dart` — `AsyncError() => LoadingPhase.start` и `'—'`
- Что: ошибка `build()` неотличима от загрузки. Правило слоёв: UI показывает `Failure.displayMessage` (+ retry).
- Почему: сейчас `build()` почти не бросает (soft-fail версии и prefs). При будущем Failure экран застынет на Start без retry и без навигации.
- Статус: open

### [medium] Знак Start/Middle и слоган без `TLogo` / `kEchatAssetPackage`

- Где: `loading_view.dart` — `VectorGraphic` + `AssetBytesLoader` без `packageName`
- Что: Done рисует `TLogo.full` (loader с пакетом). Знак и пузырь — сырые пути из `TImages`.
- Почему: Widgetbook (`ECHAT_ASSET_PACKAGE`) не найдёт знак и слоган, тогда как `TLogo` на Done найдёт. У знака нет `errorBuilder` как у `TLogo`.
- Решение: знак — `TLogo(variant: mark)`; слоган — loader с `kEchatAssetPackage`.
- Статус: open

### [low] `ref.listen` без `fireImmediately`

- Где: `loading_screen.dart`
- Что: callback вызывается только на последующих изменениях провайдера.
- Почему: на холодном старте `destination` появляется после таймлайна, listen успевает. Если экран пересоздадут при уже готовом `destination` (провайдер ещё жив), splash останется без перехода.
- Решение: `fireImmediately: true` и та же проверка `next.value`.
- Статус: open

### [low] Подпись версии: инверсия темы и размер

- Где: `loading_view.dart` — `Text('Версия $version')`
- Что: в тёмной теме берётся `TTextTheme.lightTextTheme`, в светлой — `darkTextTheme`; цвет перезаписывается. `titleLarge` — 18 / w600, в design_kimi версия 14 / w500. Макет кита: `Version 2.1.0`; в UI — `Версия …`.
- Почему: цвет сейчас держит `copyWith`; устойчивый источник — `Theme.of(context).textTheme.bodyMedium` и `colorScheme.secondary`.
- Статус: open

### [low] `mark()` и `_buildLogo` вместо приватных виджетов

- Где: `loading_view.dart`
- Что: локальная функция на каждый rebuild; `_buildLogo` возвращает `AnimatedScale`. Фазы Start и Done — два разных дерева в одном `build`.
- Почему: view ~128 строк; композицию проще читать через `_LoadingMark` / `_LoadingSlogan` / `_LoadingVersion` в том же файле.
- Статус: open

### [low] Нет `SafeArea`; Done без горизонтальных полей макета

- Где: `loading_view.dart` — Done `EdgeInsets.only(top: 60, bottom: 45)`
- Что: вырез и home indicator не учтены. design_kimi Done: `56 / 32 / 40`. Пузырь центрируется `spaceBetween`, а не `Expanded` + центр оставшегося места.
- Почему: на устройствах с вырезом логотип Done уедет под статус-бар.
- Статус: open

### [low] `TLogo.full` задаётся шириной 118/141

- Где: `loading_screen.dart` — `widthLogoEchat`
- Что: макет задаёт высоту 40 / 48. При viewBox 465×158 ширина 118/141 даёт ту же высоту.
- Почему: визуально совпадает; prop `height` у `TLogo` ближе к контракту макета.
- Статус: open (не блокер)

### [info] Introduce после splash — заглушка

- Где: `introduce_screen.dart` — текст `Introduce`
- Что: `goNamed('introduce')` откроет заглушку. Карусель и запись `onboardingSeen` ещё впереди (roadmap §2.1).
- Статус: open (вне loading view)

## Декомпозиция

Отдельные файлы на SVG и копии под tablet/desktop не заводить. Пара screen/view остаётся.

1. **Smart**: `listen` с `fireImmediately`; разбор `AsyncValue` с веткой ошибки; размеры — именованный набор (`markWidth`, `fullLogoHeight`, `sloganWidth`).
2. **Dumb**: две раскладки уже есть. Вынести `_LoadingMark`, `_LoadingSlogan`, `_LoadingVersion`. Done: `SafeArea` + `Expanded` вокруг пузыря.
3. Знак Start/Middle — через `TLogo.mark`.

Поток Loading → Login/Introduce по текущему коду рабочий. Следующий практичный шаг — ассеты Widgetbook (`TLogo.mark` + `packageName` у слогана) и полировка Done.
