# Ревью: LoadingScreen + LoadingView

Дата: 2026-12-17  
Контекст: первое ревью smart/dumb экрана загрузки (раньше screen/view были пустые — `2026-12-15-loading-controller-check-2.md`)  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_screen.dart`
- `lib/src/features/onboarding/presentation/loading/loading_view.dart`

Сверялись с `layer-presentation`, `file-naming` и контрактом `LoadingState.readyToNavigate`.

## Вердикт

Разделение screen/view намечено верно (Riverpod только в smart, view без `ref`). В текущем виде экран не доводит контракт контроллера: не слушает `destination` и не уходит с splash. View знает `AppBreakpoint` и дублирует `TLogo` сырым `VectorGraphic`. Файл на ~110 строк дробить на много файлов не нужно: вынести метрики в smart и два приватных виджета внутри view.

## [high] Smart не навигирует по `readyToNavigate`

- Где: `loading_screen.dart`
- Что: `build` только рисует `LoadingView`. `ref.listen` / `context.go` нет, хотя `LoadingController` и `LoadingState` прямо говорят, что smart уходит на Introduce или Login, когда `destination != null`.
- Почему: после `doneHold` splash остаётся навсегда. Контракт слоёв: navigation — ответственность smart.
- Замечание рядом (вне этих двух файлов): в `app_router.dart` нет маршрутов `/loading` и `/introduce`, `initialLocation` — `/login`. `listen` без маршрутов не закроет поток.
- Статус: open

## [high] Dumb знает `AppBreakpoint`

- Где: `loading_view.dart` — поле `breakpoint`, импорт `breakpoints.dart`, тернарники `phone ? 88 : 120` и аналоги для wordmark/slogan
- Что: пороги и выбор размеров живут во view. Правило presentation: dumb не знает `AppBreakpoint`; smart маппит breakpoint в конкретные props (`double` ширины/высоты) через `switch` или `ResponsiveBuilder`.
- Почему: view нельзя переиспользовать и тестировать без enum брейкпоинтов; следующий макет (tablet ≠ desktop) снова раздует тернарники внутри вёрстки.
- Статус: open

## [medium] `.value` и чужой fallback версии

- Где: `loading_screen.dart` — `ref.watch(loadingControllerProvider).value` и `state?.version ?? '1.0.0'`
- Что: `AsyncLoading` / `AsyncError` схлопываются в фазу `start` и строку `1.0.0`. У контроллера fallback — `'—'`, версия приходит только после `PackageInfo`.
- Почему: на первом кадре подпись мигает `1.0.0`, затем сменяется реальной. Ошибка `build()` контроллера не видна: экран навсегда на start и не навигирует (навигации и так нет).
- Статус: open

## [medium] Логотипы в обход `TLogo` и пакета ассетов

- Где: `loading_view.dart` — три `VectorGraphic` + `AssetBytesLoader(TImages.…)`
- Что: `TLogo` уже выбирает light/dark, `errorBuilder` и `kEchatAssetPackage`. View повторяет пути и не передаёт `packageName`. Слоган в `TLogo` не входит — для него отдельный маленький виджет уместен, знак и wordmark — нет.
- Почему: в Widgetbook (`ECHAT_ASSET_PACKAGE`) знак на splash не найдётся, тогда как `TLogo` на остальных экранах найдётся. Комментарий `LoadingPhase.done` обещает `TLogo.full`, код этого не делает.
- Статус: open

## [low] Тема подписи версии перепутана и обходится

- Где: `loading_view.dart`, `Text('Версия $version')`
- Что: в тёмной теме берётся `TTextTheme.lightTextTheme`, в светлой — `darkTextTheme`; цвет сразу перезаписывается (`lightBlue500` / `blue500`), `fontWeight` — на `w500` поверх `w600` у `titleLarge`. Плюс `Colors.grey` в `ColorFilter` мимо `TColors`.
- Почему: визуально цвет сейчас задаёт `copyWith`, инверсия темы не видна. Стиль хрупкий: правильный источник — `Theme.of(context).textTheme` и `colorScheme.primary`.
- Статус: open

## [low] `build` view собирает логотип локальной функцией

- Где: `Widget mark()` и `_buildLogo` внутри `loading_view.dart`
- Что: замыкание на каждый rebuild, конкретный возврат `AnimatedScale`, знак создаётся дважды (призрак + яркий слой — это нормально для стека).
- Почему: `build` трудно читать; фаза `done` выкидывает анимированный знак без перехода (отдельные ветки `if`). Для макета Start → Middle → Done это допустимо, если смена кадра резкая.
- Статус: open

## Декомпозиция

Отдельные файлы на каждый SVG не заводить. Оставить пару screen/view и вынести из view знание брейкпоинта.

1. **Smart** (`loading_screen.dart`): `ref.listen` → `context.goNamed`, когда появился `destination`; `switch` по `appBreakpointProvider` → числа (`markWidth`, `wordmarkWidth`, `wordmarkHeight`, `sloganWidth`). Именованный набор размеров — приватный класс или top-level константы рядом со screen, без `AppBreakpoint` во view.
2. **Dumb** (`loading_view.dart`): props `phase`, `version` и четыре `double`. `build` — `Column` из двух веток фазы.
3. **Приватные виджеты в том же файле** (префикс `T` и `t_*.dart` — если виджет уедет в `shared/` или начнёт переиспользоваться):
   - `_LoadingMark` — `AnimatedScale` + приглушённый и яркий `TLogo(variant: mark)`;
   - `_LoadingDone` — `TLogo(variant: full)` и слоган (`AssetBytesLoader` + `kEchatAssetPackage`);
   - `_LoadingVersion` — подпись через тему.

`LoadingPhase` во view оставить: это UI-состояние, не брейкпоинт.
