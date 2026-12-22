# Ревью: LoadingScreen + LoadingView (повтор)

Дата: 2026-12-19  
Контекст: повторное ревью smart/dumb после правок; предыдущий лог — `2026-12-17-loading-screen-view.md`  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_screen.dart`
- `lib/src/features/onboarding/presentation/loading/loading_view.dart`

Сверялись с `layer-presentation`, `go-router`, `file-naming`, контрактом `LoadingState.readyToNavigate`, макетами Figma / design_kimi (`Loading _ Start|Middle|Done`) и `docs/architecture_echat.md` §5.1.

Analyzer по этим двум файлам: замечаний нет.

## Вердикт

Каркас smart/dumb стал ближе к правилам: view больше не знает `AppBreakpoint`, smart слушает контроллер. Холодный старт всё ещё не доводится до Introduce/Login: `context.go` получает имя маршрута вместо path, маршрутов `/loading` и `/introduce` в `GoRouter` нет. Макет Start/Middle/Done разъехался: размеры знака и пузыря перепутаны, версия видна на всех фазах, компоновка Start — знак сверху, а не по центру. Знак на Start больше не схлопывается в ноль (повторная сверка 2026-12-19 ниже).

Файловую нарезку на отдельные `t_*.dart` не делать. Достаточно починить контракт навигации, вернуть размеры из макета и два приватных виджета внутри view.

## Статус прошлого ревью (`2026-12-17`)

| Finding | Было | Сейчас |
| --- | --- | --- |
| Smart не навигирует по `readyToNavigate` | open | **частично**: `ref.listen` есть; `context.go(destination?.name)` ломает переход |
| Dumb знает `AppBreakpoint` | open | **fixed** — размеры приходят props |
| `.value` и fallback `'1.0.0'` | open | **частично**: fallback `'—'` как у контроллера; `AsyncLoading`/`AsyncError` всё ещё схлопываются в `start` без сигнала ошибки |
| Логотипы в обход `TLogo` и `kEchatAssetPackage` | open | **частично**: Done — `TLogo.full`; знак и слоган — сырой `VectorGraphic` без `packageName` |
| Тема подписи версии перепутана | open | **open** |
| `build` собирает логотип локальной функцией | open | **open** |
| Маршруты `/loading` и `/introduce` (рядом) | open | **fixed** (роутер, см. `2026-12-19-app-router-onboarding.md`) |

## Findings

### [critical] `context.go` получает имя маршрута, не path

- Где: `loading_screen.dart` — `context.go(destination?.name ?? '/')`
- Что: `AppRoute.login.name` даёт `'login'`, путь в роутере — `'/login'`. `context.go` принимает location (path). Имя маршрута — для `context.goNamed`. Fallback `'/'` в дереве маршрутов отсутствует.
- Почему: даже при выставленном `destination` splash не уходит на Login/Introduce. Контракт слоёв: навигация — ответственность smart; правило `go-router` — `context.go` / `goNamed`.
- Решение: `if (!context.mounted) return; context.goNamed(destination.name);` после проверки `next.value`.
- Статус: open

### [high] Маршруты Loading и Introduce не подключены

- Где: `lib/src/utils/router/app_router.dart` (вне ревьюируемых файлов, блокирует контракт screen)
- Что: в `AppRoute` есть `loading` и `introduce`, в `GoRouter.routes` их нет. `initialLocation` — `'/login'`. `LoadingScreen` никуда не вставлен.
- Почему: listen на `destination: introduce` упадёт (`goNamed` не найдёт маршрут). Cold start минует splash. Roadmap §2.1: `initialLocation` — `/loading`.
- Статус: fixed
- Исправление: в `app_router.dart` добавлены `/loading` и `/introduce`, `initialLocation: '/loading'`. Повторная сверка — `codereview/2026-12-19-app-router-onboarding.md`.

### [high] На фазе Start знак масштабируется в ноль

- Где: `loading_view.dart` — `revealed = phase == LoadingPhase.middle`, `AnimatedScale(scale: revealed ? 1 : 0)`
- Что: на Start `revealed == false`, знак схлопывается. Макет Start — видимый приглушённый знак (opacity ~0.38, лёгкий grayscale, scale ~0.96). Middle — полная яркость и scale 1. Переход Start→Middle — появление яркости, не «из точки».
- Почему: 500 мс фазы Start пользователь видит пустой экран и подпись версии. Сломан главный кадр splash.
- Статус: fixed
- Исправление: `AnimatedScale(scale: 0)` убран. На Start остаётся нижний слой `Opacity(0.38)` + grayscale; на Middle поверх проявляется яркий знак через `AnimatedOpacity`. Повторная сверка — раздел «Повторная сверка Start» ниже.

### [high] Размеры знака и слогана перепутаны; слоган Done слишком мал

- Где: `loading_screen.dart` — `widthLogo` 300/340, `widthLogoEchat` 118/141, `widthSlogan` 88/120
- Что:
  - Start/Middle: знак по макету **88** (phone) / **120** (wide), не 300/340.
  - Done: `TLogo.full` высота **40** / **48** (ширина ~118 / ~141 при viewBox 465×158 — текущие 118/141 как ширина близки).
  - Слоган-пузырь SVG 343×320: в design_kimi ширина пузыря **min(300px, 72vw)** / **min(340px, 42vw)**. Сейчас слогану отдают 88/120 — текст в SVG нечитаем.
- Почему: 300/340 — размер пузыря Done; 88/120 — размер знака. Пропсы перекрёстно назначены.
- Статус: fixed
- Исправление: `widthLogo` 88/120, `widthSlogan` 300/340.

### [high] Компоновка Start/Middle и Done не совпадает с макетом

- Где: `loading_view.dart` — один `Column` + `MainAxisAlignment.spaceBetween`, паддинг `top: 60, bottom: 45`
- Что:
  - Start/Middle: знак должен быть **по центру** экрана; подписи версии на этих кадрах в макете нет.
  - Done: логотип сверху, пузырь в оставшемся пространстве по центру, версия снизу. `spaceBetween` с тремя детьми приблизительно это даёт только если пузырь крупный; при ширине 88 композиция пустая.
  - Версия сейчас рисуется на всех фазах.
- Почему: один `spaceBetween` не описывает два кадра макета. Нужны две ветки раскладки по `phase`.
- Статус: open

### [medium] `ref.listen` берёт `phase` из замыкания `build`, без `fireImmediately` и `mounted`

- Где: `loading_screen.dart`
- Что: условие `phase == LoadingPhase.done && readyToNavigate` читает локальный `phase` последнего rebuild, не `next.value`. `ref.listen` не вызывает callback для уже текущего значения. Нет `context.mounted`. Нет защиты от повторного `go` (флаг «уже ушли»).
- Почему: сейчас контроллер ставит `destination` через 800 мс после `done`, поэтому замыкание чаще всего успевает обновиться. Если destination и phase когда-нибудь придут одним снимком, listen может сработать со старым `phase` и больше не повториться. Remount при уже готовом `destination` оставит splash навсегда.
- Решение: в callback смотреть только `next.value` (`phase`, `destination`, `readyToNavigate`); `fireImmediately: true`; `context.mounted`.
- Статус: open

### [medium] `AsyncError` контроллера скрыт под фазой Start

- Где: `loading_screen.dart` — `AsyncError() => LoadingPhase.start` и `'—'`
- Что: ошибка `build()` неотличима от загрузки. Правило слоёв: UI показывает `Failure.displayMessage` (+ retry). Сейчас `build()` контроллера почти не бросает (soft-fail версии и prefs), но `AsyncValue` всё равно нужно разбирать через `when` / `switch` с веткой ошибки.
- Почему: при будущем Failure экран застынет на Start без retry и без навигации.
- Статус: open

### [medium] Знак Start/Middle и слоган без `TLogo` / `kEchatAssetPackage`

- Где: `loading_view.dart` — `VectorGraphic` + `AssetBytesLoader(TImages.logo*)` и `sloganBubble*`
- Что: `TLogo` уже выбирает light/dark, `errorBuilder` и `packageName`. Слоган в `TLogo` не входит — отдельный маленький виджет уместен, но loader тоже должен передавать `kEchatAssetPackage`.
- Почему: Widgetbook (`ECHAT_ASSET_PACKAGE`) не найдёт знак и пузырь, тогда как `TLogo` на Done и на остальных экранах найдёт.
- Статус: open

### [low] Подпись версии: инверсия темы, размер, строка макета

- Где: `loading_view.dart` — `Text('Версия $version')`
- Что: в тёмной теме берётся `TTextTheme.lightTextTheme`, в светлой — `darkTextTheme`; цвет перезаписывается (`lightBlue500` / `blue500`). `titleLarge` — 18 / w600, в design_kimi версия 14 / w500. Макет кита: `Version 2.1.0`; в UI — `Версия …`. `Colors.grey` в `ColorFilter` мимо `TColors`.
- Почему: сейчас цвет держит `copyWith`; правильный источник — `Theme.of(context).textTheme.bodyMedium` и `colorScheme.secondary`. Строку лучше держать как в продуктовой локали; если кит английский — зафиксировать в одном месте.
- Статус: open

### [low] Анимация и локальная функция `mark()` в `build`

- Где: `Widget mark()` и `_buildLogo` внутри `loading_view.dart`
- Что: замыкание на каждый rebuild; `_buildLogo` возвращает `Stack` без приватного виджета. Знак создаётся дважды (призрак + яркий слой — для стека это ожидаемо). Масштаб 0 на Start снят; кадр Start всё ещё неполный относительно макета (нет scale ~0.96, grayscale полный вместо лёгкого).
- Почему: `build` трудно читать; фазы лучше закрыть приватными виджетами.
- Статус: open

### [low] Нет `SafeArea`; магические отступы

- Где: `loading_view.dart` — `EdgeInsets.only(top: 60, bottom: 45)`
- Что: вырез и home indicator не учтены. design_kimi: Start padding 48; Done `56 / 32 / 40`.
- Почему: на устройствах с вырезом логотип Done уедет под статус-бар.
- Статус: open

### [info] Что уже соответствует правилам

- Smart — `ConsumerWidget`; dumb — `StatelessWidget` без Riverpod.
- Breakpoint читается только в screen; tablet и desktop получают одни размеры (wide).
- Имена файлов `loading_screen` / `loading_view` по `file-naming`. View не обязан называться `t_*`.
- Комментарии в view на русском.
- `widthLogoEchat` 118/141 согласован с высотой full-логотипа 40/48.

## Декомпозиция

Отдельные файлы на каждый SVG и отдельные view «для tablet/desktop» не заводить. Пара screen/view остаётся. `LoadingPhase` во view оставить: это UI-состояние, не брейкпоинт.

1. **Smart** (`loading_screen.dart`):
   - `ref.listen` + `fireImmediately` → `context.goNamed(destination.name)` по `next.value`;
   - `asyncState.when` / `switch` (data / loading / error);
   - `switch` по `appBreakpointProvider` (phone | wide) → именованный набор размеров: `markWidth` 88/120, `fullLogoHeight` 40/48, `sloganWidth` 300/340;
   - набор размеров — приватный класс или константы рядом со screen / в `TSizes`, без `AppBreakpoint` во view.

2. **Dumb** (`loading_view.dart`): props `phase`, `version` и размеры. Две раскладки:
   - Start/Middle — знак по центру (`Center` / `Expanded`);
   - Done — колонка: логотип, `Expanded` + пузырь, версия.

3. **Приватные виджеты в том же файле** (префикс `T` и `t_*.dart` — если виджет уедет в `shared/`):
   - `_LoadingMark` — `TLogo(variant: mark)` + приглушение Start и проявление Middle (opacity / grayscale / scale ~0.96→1);
   - `_LoadingDoneBrand` — уже есть `TLogo(variant: full)`;
   - `_LoadingSlogan` — `AssetBytesLoader` + `kEchatAssetPackage`;
   - `_LoadingVersion` — подпись через тему, только на Done.

4. **Рядом, не в этих файлах**: маршруты `/loading`, `/introduce` и `initialLocation: '/loading'` в `app_router.dart`.

`_buildLogo` как метод с возвратом виджета убрать: виджеты композиции — классы, не хелперы в state view.

## Повторная сверка Start (2026-12-19)

Контекст: автор убрал `AnimatedScale(scale: revealed ? 1 : 0)` в `loading_view.dart`. Сверялись кадры Start/Middle с Figma и `docs/design_kimi/tokens.css` (`.splash-mark.is-start` / `.is-middle`). Analyzer по `loading_view.dart` и `loading_screen.dart`: замечаний нет. Живой splash на устройстве не запускался.

### Что сделано верно

- На Start `revealed == false`, яркий слой `AnimatedOpacity` имеет opacity 0, нижний слой с `opacity: 0.38` остаётся видимым.
- На Middle яркий слой проявляется за 350 мс поверх приглушённого. Переход — появление яркости, не рост из точки.
- `revealed` снова означает только «полная яркость», масштаб больше не прячет знак.

### [low] Кадр Start ещё не совпадает с макетом анимации знака

- Где: `loading_view.dart` — `_buildLogo`
- Что: макет Start — один знак: opacity `.38`, лёгкий grayscale (`.35` light / `.4` dark), `scale(.96)`. Сейчас нижний слой обесцвечен полностью (`BlendMode.saturation` + `Colors.grey`), масштаб всегда 1. На Middle нижний приглушённый слой остаётся под ярким.
- Почему: знак уже виден, но Start выглядит серее и крупнее макета; переход Start→Middle без лёгкого увеличения.
- Статус: partially fixed
- Исправление: масштаб Start/Middle теперь `0.96` → `1` (`AnimatedScale`). Полный grayscale нижнего слоя остаётся. Повторная сверка — раздел «Повторная сверка масштаба Start» ниже.

### [high] Компоновка и размер знака Start по-прежнему не из макета

- Где: `loading_view.dart` — `Column` + `spaceBetween` и версия на всех фазах; `loading_screen.dart` — `widthLogo` 300/340
- Что: после снятия `scale: 0` знак виден, но стоит сверху, рядом с версией, и шириной пузыря Done. Макет Start — знак 88/120 по центру, без версии.
- Почему: исправление видимости не закрывает кадр Start целиком.
- Статус: open (см. findings выше про размеры и компоновку)

## Повторная сверка масштаба Start (2026-12-19)

Контекст: автор вернул `AnimatedScale` в `_buildLogo`: `scale: revealed ? 1 : 0.96`. Сверялись с `.splash-mark.is-start` / `.is-middle` в `docs/design_kimi/tokens.css`. Analyzer по `loading_view.dart` и `loading_screen.dart`: замечаний нет. Живой splash на устройстве не запускался.

### Что сделано верно

- На Start знак не схлопывается: масштаб `0.96`, приглушённый слой виден.
- На Middle масштаб `1`, яркий слой проявляется за 350 мс. Длительность совпадает с `transition: … .35s ease` в ките.
- `revealed` по-прежнему означает полную яркость, а не «показать знак».

### [low] Grayscale на Start всё ещё полный

- Где: `loading_view.dart` — `ColorFilter.mode(Colors.grey, BlendMode.saturation)`
- Что: кит задаёт `grayscale(.35)` в light и `grayscale(.4)` в dark. Текущий фильтр снимает насыщенность целиком.
- Почему: знак на Start будет серее макета Figma, где голубой ещё читается.
- Статус: fixed
- Исправление: `ColorFilter.matrix` с долей `0.35` / `0.4`. Повторная сверка — раздел «Повторная сверка grayscale Start» ниже.

### [high] Компоновка и размер знака Start без изменений

- Где: `loading_view.dart` — знак сверху и версия на Start/Middle; `loading_screen.dart` — `widthLogo` 300/340
- Что: масштаб `0.96` не меняет ни центр кадра, ни ширину знака 88/120.
- Статус: partially fixed
- Исправление: автор вынес Start/Middle в `Center` без версии. Размер знака 88/120 по-прежнему в `loading_screen.dart` не выставлен.

## Повторная сверка grayscale Start (2026-12-19)

Контекст: полный `BlendMode.saturation` заменён на частичную матрицу обесцвечивания. Analyzer по `loading_view.dart`: замечаний нет. Живой splash на устройстве не запускался.

### Что сделано верно

- На Start нижний слой обесцвечивается на `0.35` в светлой теме и `0.4` в тёмной, как `.splash-mark.is-start` в design_kimi.
- Opacity `0.38` и scale `0.96` сохранены.
- На Middle яркий слой по-прежнему проявляется поверх без фильтра.

### [high] Размер знака Start всё ещё 300/340

- Где: `loading_screen.dart` — `widthLogo`
- Что: макет Start/Middle — знак 88 / 120.
- Статус: fixed
- Исправление: `widthLogo` 88/120; слогану возвращены 300/340.
