# Code review: `appBreakpointProvider` + `ResponsiveBuilder`

Дата: 2026-11-30  
Контекст: экспертное ревью `lib/src/utils/providers/app_breakpoint_provider.dart` (+ контракт `breakpoints.dart`, сверка с `architecture_echat.md` §4.1 / §4.1.1 и правилами `riverpod`, `layer-presentation`).

---

## Ревью #1

### Вердикт

**Approve with comments.** Контракт слоёв и codegen соблюдены: keepAlive-провайдер без `BuildContext`, пороги только из `TBreakpoints` / `appBreakpointFromWidth`, `ResponsiveBuilder` — smart-only. Критичных блокеров нет. Перед активным использованием в shell стоит закрыть лишние invalidate, выбор view и eager-children у `ResponsiveBuilder`.

### Что сделано хорошо

- `@Riverpod(keepAlive: true)` + `part '*.g.dart'` — по правилу `riverpod`; ширина не дублируется в фичах.
- Источник без `MediaQuery` в subtree — устойчивее к локальным overrides; observer снимается в `ref.onDispose`.
- Fallback `views.isEmpty → phone` безопасен для раннего/тестового биндинга.
- `ResponsiveBuilder` + цепочка `desktop ?? tablet ?? phone` совпадает с §4.1.1; dumb не тащит Riverpod.
- `appBreakpointFromWidth` чистый и легко тестируемый отдельно от провайдера.

### Findings

#### [high] `didChangeMetrics` всегда делает `invalidateSelf`

- Где: `_AppBreakpointMetricsObserver` → `ref.invalidateSelf` (стр. 26, 40)
- Что: колбэк срабатывает на клавиатуру, inset’ы, изменение только высоты, DPR и т.п. При каждом вызове провайдер пересоздаётся: `removeObserver` + новый `addObserver`, даже если `AppBreakpoint` не изменился. У потребителей Riverpod обычно не нотифицирует при `==`, но churn observer’а и лишняя работа `create` остаются.
- Почему: на phone при открытии IME это будет частый путь; в shell с несколькими `watch` — лишняя стоимость без пользы.
- Статус: fixed
- Фикс: `AppBreakpointNotifier` (`name: 'appBreakpointProvider'`); `_syncFromMetrics` пишет в `state` только при смене breakpoint; observer один на жизнь keepAlive.

#### [high] `views.first` вместо implicit / primary view

- Где: `appBreakpoint` → `binding.platformDispatcher.views.first` (стр. 18–21)
- Что: порядок в `views` не контракт «главное окно приложения». На multi-window (desktop) и части embedder’ов первый элемент может быть не тем view, где UI. Документация §4.1 допускает `MediaQuery.sizeOf` / Window; код берёт произвольный view из списка.
- Почему: shell (bar/rail/sidebar) может переключиться по ширине «чужого» окна.
- Статус: fixed
- Фикс: `primaryViewLogicalWidth` — `implicitView`, иначе `views.first`, иначе `null` → phone.

#### [medium] `ResponsiveBuilder` eagerly создаёт все children

- Где: API `phone` / `tablet` / `desktop` как `Widget` (стр. 57–81); пример в dartdoc и §4.1.1
- Что: вызывающий код инстанцирует все переданные виджеты в своём `build` до выбора ветки. В дерево попадает один child, но конструкторы и поддеревья остальных уже созданы (и при сложных layout — дорого).
- Почему: классический антипаттерн vs `LayoutBuilder` / builder-callback API (`WidgetBuilder` / `Widget Function()`).
- Статус: fixed
- Фикс: параметры — `WidgetBuilder` / `WidgetBuilder?`; §4.1.1 и `layer-presentation` обновлены.

#### [medium] Нет тестов на провайдер / маппинг ширины

- Где: нет `*_test.dart` рядом; roadmap упоминает override `appBreakpointProvider`
- Что: `appBreakpointFromWidth` и смена breakpoint при metrics не покрыты. Регрессии порогов (600 / 1024) и equality-обновлений поймаются только вручную.
- Почему: провайдер — единая точка адаптивности всего приложения.
- Статус: fixed
- Фикс: `test/.../breakpoints_test.dart`, `test/.../app_breakpoint_provider_test.dart` (пороги, width, fallback, lazy builders).

#### [low] Docs §4.1 расходятся с реализацией

- Где: `docs/architecture_echat.md` — «`MediaQuery.sizeOf(context)` или `Window`»; код — `FlutterView.physicalSize / devicePixelRatio`
- Что: поведение близко к logical width view, но не идентично subtree-`MediaQuery`. Читатель docs ожидает context-based источник.
- Почему: при отладке «почему breakpoint не как MediaQuery» будет ложный след.
- Статус: fixed
- Фикс: §4.1 / §4.6 и диаграмма описывают `implicitView` + Notifier.

#### [low] Лишний `///` у локальной переменной

- Где: стр. 25–26 — dartdoc на `final observer = …` внутри функции; дубль текста у класса (стр. 33)
- Что: локальные переменные не публикуются в dartdoc; комментарий шумит.
- Почему: стиль / DX.
- Статус: fixed
- Фикс: после перехода на Notifier локальный `///` убран.

---

## Ревью #2 (патч по findings #1)

Дата: 2026-11-30  
Контекст: закрытие open-пунктов ревью #1.

### Вердикт

**Fixed.** Все findings #1 закрыты в коде + тестах + docs/rules.

---

## Вне скоупа этого файла (не findings)

- Пороги `TBreakpoints` (600 / 1024) и enum — согласованы с правилами; замечаний нет.
- Размещение `ResponsiveBuilder` в `providers/` — сознательно по architecture/roadmap; не считать нарушением без смены docs.
