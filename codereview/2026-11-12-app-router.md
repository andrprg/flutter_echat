# Code review: GoRouter (`app_router.dart` + `MaterialApp.router`)

Дата: 2026-11-12

> Актуальная сверка дерева после `StatefulShellRoute`: `codereview/2026-12-07-app-router.md`. Пункты ниже фиксируют состояние на 2026-11-12.  
Контекст: roadmap §0.4, первый пункт — `MaterialApp.router` + конфиг `GoRouter` в `lib/src/utils/router/app_router.dart`. Сверка с `architecture_echat.md` §4.10 и правилом `go-router`. `go_router` 18.0.1.

Следующие пункты §0.4 (`StatefulShellRoute`, bar/rail, `redirect`, master–detail) в этот сеанс не входили. Замечания ниже — про то, что уже смержено в конфиг и что помешает вставить shell без переписывания дерева.

---

## Ревью #1

### Вердикт

**Request changes.** `EChatApp` правильно отдаёт `routerConfig` из keepAlive-провайдера. Сам `GoRouter` в debug не создаётся: два маршрута делят имя `profileEdit`. Дерево плоское, часть имён из `AppRoute` не зарегистрирована, detail-маршруты не вложены и не читают `:id`.

### Что сделано хорошо

- `EChatApp` — `ConsumerWidget`, `ref.watch(appRouterProvider)`, `MaterialApp.router`. `home` / `onGenerateRoute` нет. `ProviderScope` в `main.dart`.
- Провайдер: `@Riverpod(keepAlive: true) class AppRouter` — допустимый вариант из §4.10 (notifier рядом с деревом, не отдельный ручной `Provider`). В `app_router.g.dart` `isAutoDispose: false`.
- `build()` не вызывает `ref.watch`, поэтому экземпляр `GoRouter` не пересоздаётся на каждый кадр.
- `/login` и `/register` — отдельные top-level маршруты, не внутри вкладок. `initialLocation: '/login'` согласован с тем, что auth-guard ещё нет.
- Навигация фич через `go_router`, ручного `Navigator.push` в `lib/` нет.

### Findings

#### [critical] Дублируется имя маршрута `profileEdit`

- Где: `lib/src/utils/router/app_router.dart` — `GoRoute` `/profile` и `/profile/edit`, оба `name: AppRoute.profileEdit.name`
- Что: `go_router` 18.0.1 в `_cacheNameToPath` делает `assert`, что имя уникально (`configuration.dart`). В debug/profile создание `GoRouter` бросает `AssertionError`: `duplication fullpaths for name "profileEdit":/profile, /profile/edit`. Приложение не доходит до первого кадра. В release assert снимается, и имя молча перезаписывается на `/profile/edit`: `goNamed('profileEdit')` открывает редактирование, а не профиль.
- Почему: имя в `GoRouter` — ключ `namedLocation` / `goNamed`. Один ключ на два path ломает и старт, и будущую навигацию по имени.
- Статус: open
- Направление фикса: у `/profile` своё имя (например `AppRoute.profile`), у `/profile/edit` — `profileEdit`. Имена в таблице уникальны.

#### [high] В маршруты попали не те типы: state и dumb-view

- Где: `/profile/edit` → `const EditProfileState()` из `edit_profile_state.dart`; `/profile/view` → `const ProfileView()` из `profile_view.dart`
- Что: по `file-naming` `*_state.dart` — снимок UI-состояния, `*_screen.dart` — smart-экран маршрута, `*_view.dart` — dumb без Riverpod и без роутера. `ProfileView` объявлен как `ConsumerWidget` и повешен как страница рядом с `ProfileScreen` на `/profile`.
- Почему: когда `EditProfileState` станет моделью состояния, маршрут перестанет компилироваться. Dumb на route нарушает §4.10: один smart на route, view получает props от screen. Два профиля (`/profile` и `/profile/view`) расходятся с картой §4.10 (`/profile` — одна ветка shell).
- Статус: partial
- Исправление: `/profile/edit` теперь собирает `EditProfileScreen`. `ProfileView` по-прежнему сам является `GoRoute` — см. ревью #2.

#### [high] `AppRoute` и таблица маршрутов расходятся

- Где: enum `AppRoute.groups`, `AppRoute.groupThread` — маршрутов нет. В таблице нет `/groups` и `/groups/:id`. Есть экраны `GroupListScreen`, `GroupThreadScreen`, они не подключены.
- Что: `goNamed(AppRoute.groups.name)` / `namedLocation` в debug падают с `unknown route name`. Ветка Groups из §4.10 не из чего собрать.
- Почему: enum заявлен как контракт path, а половина значений — мёртвые константы. Shell (следующий пункт §0.4) ждёт четыре ветки: `/chats`, `/groups`, `/profile`, `/more`.
- Статус: open
- Направление фикса: либо зарегистрировать маршруты на существующие smart-экраны, либо убрать из enum то, чего нет в дереве. Не оставлять имя без `GoRoute`.

#### [high] `/chats` и `/chats/:id` — соседи, параметр `:id` выбрасывается

- Где: два корневых `GoRoute` с полными path; builder `ChatThreadScreen` не читает `state.pathParameters['id']`. То же для `/groups/:id/info` → `GroupInfoScreen` без id.
- Что: URL `/chats/42` матчится, но экран не получает id. Маршруты не вложены (`/chats` + child `path: ':id'`), поэтому при совпадении detail родительский route не остаётся в матче. Для master–detail §4.3 / §4.10 родитель (`ChatsShellScreen`) должен жить вместе с child и читать тот же `id`.
- Почему: `context.go('/chats/$id')` из roadmap фазы 3 на этой таблице подменяет весь экран и теряет идентификатор. Позже дерево придётся переписать, а не дополнить shell.
- Статус: open
- Направление фикса: вложить `:id` в родитель `/chats` (и аналогично groups). В builder прокинуть `state.pathParameters['id']` в smart-экран (или в shell, когда он появится). Пока экран-заглушка — параметр хотя бы не игнорировать в сигнатуре builder.

#### [medium] Дерево не отделяет auth от вкладок приложения

- Где: все `GoRoute` в одном плоском `routes:`
- Что: `/login` стоит в одном списке с `/chats`, `/profile`, `/groups/create`. `StatefulShellRoute` в этот пункт roadmap не входит, но §4.10 шаг 1 уже задаёт форму: auth снаружи, вкладки — ветки `StatefulShellRoute.indexedStack`. Сейчас authenticated path нельзя обернуть shell, не перенося каждый маршрут.
- Почему: Login не должен получать bottom bar / rail. Плоский список этому не противоречит только пока shell нет; первая же вставка `NavShell` — перестройка, а не добавление builder.
- Статус: open
- Направление фикса: при следующем пункте §0.4 вынести `/chats`, `/groups`, `/profile`, `/more` в `StatefulShellBranch`, login/register оставить соседями shell. `/groups/create` и `/profile/edit` — вложенные routes своих веток (у create — статический сегмент, не `:id`).

#### [medium] Нет `/more` и обработки неизвестного location

- Где: `GoRouter` без `errorBuilder`; в `AppRoute` нет `more`
- Что: `/`, `/more`, `/groups` (и любой незарегистрированный path) попадают на стандартный error screen `go_router`. Четвёртая вкладка shell из §4.9 не зарезервирована. `more_screen.dart` пустой — маршрут можно не рисовать UI, но path для ветки нужен.
- Почему: deep link и будущий `goBranch(3)` не на что опереться. Дефолтная ошибка не на теме приложения и не на русском.
- Статус: open
- Направление фикса: завести `AppRoute.more` → `/more` на smart-заглушку. `errorBuilder` — простой экран «маршрут не найден» без логики фич.

#### [low] Устаревший dartdoc

- Где: комментарий над `AppRoute` — «заготовка», «после добавления пакета `go_router`», `MaterialApp.router` как будущее
- Что: пакет подключён, `MaterialApp.router` уже в `app.dart`. Комментарий описывает не тот файл.
- Почему: следующий шаг (§0.4 shell) будут искать по этому тексту и решать, что роутер ещё не подключён.
- Статус: open
- Направление фикса: коротко описать фактический контракт: keepAlive `GoRouter`, auth снаружи, имена из `AppRoute` уникальны. Shell и `redirect` пометить как следующие пункты, не как «пакета ещё нет».

#### [low] Форматирование таблицы маршрутов

- Где: аргументы `GoRoute` в одну строку, пробелы после запятых скачут (`path: '/login',name:`)
- Что: при уникальных именах и вложенности diff станет нечитаемым.
- Почему: стиль, на поведение не влияет.
- Статус: open
- Направление фикса: один аргумент на строку, когда дерево будут вкладывать.

### Вне scope этого пункта (не findings)

- `StatefulShellRoute`, `NavShell`, bar/rail — следующие чекбоксы §0.4. Сейчас их нет, это ожидаемо.
- `redirect` / `refreshListenable` — фаза 2.7. Пока guard нет, `initialLocation: '/login'` корректен. Когда в `build()` появится сессия, не `ref.watch` её напрямую: новый `GoRouter` сбросит стек. Для реакции на login/logout — `ref.listen` + `refresh`, как в §4.10.
- Баннер ошибок в `MaterialApp.router.builder` — §10.5, к этому пункту не относится.
- Расхождение формулировок: правило `go-router.mdc` кладёт провайдер в `utils/providers/`, §4.10 явно разрешает notifier в `app_router.dart`. Код совпадает с архитектурой.

### Итог по чекбоксу roadmap

Пункт «`MaterialApp.router` + конфиг `GoRouter`» **не закрыт**: хост приложения готов, конфиг маршрутов в debug не стартует и не совпадает с картой §4.10. Чекбокс в `docs/roadmap.md` не отмечен.

---

## Ревью #2

Дата: 2026-11-12 (повторная сверка того же diff).

### Что изменилось с ревью #1

`/profile/edit` собирает `EditProfileScreen`, не `EditProfileState`. `edit_profile_screen.dart` — заглушка `ConsumerWidget`. Остальной `app_router.dart` совпадает с прошлым ревью: те же path, те же имена, плоский список, dartdoc «заготовка». `nav_shell.dart` есть и пустой, в `GoRouter` не подключён. `EChatApp` по-прежнему только `MaterialApp.router`.

### Вердикт

**Request changes.** Хост приложения готов. Конфиг по-прежнему не создаёт `GoRouter` в debug из-за дубля имени `profileEdit`.

### Findings

#### [critical] Дублируется имя маршрута `profileEdit`

- Где: `app_router.dart` — `/profile` и `/profile/edit`, оба `name: AppRoute.profileEdit.name`
- Что: без изменений с ревью #1. `go_router` 18.0.1 в debug бросает `AssertionError` на старте (`duplication fullpaths for name "profileEdit":/profile, /profile/edit`). В release имя молча указывает на `/profile/edit`. У профиля нет своего значения в `AppRoute`: экран `ProfileScreen` висит на имени редактирования.
- Почему: именованная навигация и сам запуск debug-сборки.
- Статус: open

#### [high] `ProfileView` остаётся маршрутом

- Где: `GoRoute` `/profile/view` → `const ProfileView()`; импорт `profile_view.dart` в `app_router.dart`
- Что: dumb-view подключён как страница. Рядом `/profile` уже открывает `ProfileScreen`. В §4.10 одна ветка `/profile`, view рисуется внутри screen.
- Почему: route обязан вести на smart. Два path на один раздел разъедутся, когда shell получит ветку profile.
- Статус: open
- Направление фикса: убрать `/profile/view` из дерева и из `AppRoute`, пока это не отдельный экран. `ProfileView` оставить дочерним виджетом `ProfileScreen`.

#### [high] `AppRoute.groups` и `AppRoute.groupThread` без `GoRoute`

- Где: enum объявляет `/groups` и `/groups/:id`. В `routes` есть только `/groups/:id/info` и `/groups/create`. `GroupListScreen` и `GroupThreadScreen` в конфиг не импортируются.
- Что: `goNamed(AppRoute.groups.name)` в debug — `unknown route name`. Location `/groups` и `/groups/42` попадают на error screen, при этом `/groups/42/info` открывается.
- Почему: enum — контракт path. Ветка Groups для следующего пункта §0.4 не из чего собрать.
- Статус: open

#### [high] Detail-маршруты не вложены и не читают `:id`

- Где: корневые `/chats` и `/chats/:id`; `/groups/:id/info` без родителей `/groups` и `/groups/:id`. Builders: `const ChatThreadScreen()`, `const GroupInfoScreen()`.
- Что: `state.pathParameters['id']` никуда не передаётся. Совпадение `/chats/42` не держит в матче маршрут списка: для master–detail §4.3 родитель и `:id` должны быть вложены.
- Почему: deep link есть, идентификатора чата или группы у экрана нет. Shell потом не обернёт эту таблицу, её нужно перестроить.
- Статус: open
- Направление фикса: `/chats` + child `path: ':id'`; `/groups` + child `:id`, у него child `info`; статический `/groups/create` отдельным сегментом, не как значение `:id`. В builder передать `id` в smart.

#### [medium] Auth и вкладки в одном плоском списке

- Где: один `routes:` от `/login` до `/groups/create`
- Что: форма из §4.10 (auth снаружи, четыре ветки внутри `StatefulShellRoute`) ещё не намечена. `StatefulShellRoute` в этот чекбокс не входит; текущий список всё равно придётся переносить целиком.
- Статус: open

#### [medium] Нет `/more` и `errorBuilder`

- Где: `GoRouter(...)` без `errorBuilder`; в `AppRoute` нет `more`. `more_screen.dart` пустой.
- Что: `/`, `/more`, `/groups` показывают стандартный error screen пакета.
- Статус: open

#### [low] Dartdoc описывает ещё не подключённый пакет

- Где: комментарий над `AppRoute`
- Что: текст про «после добавления `go_router`» и будущий `MaterialApp.router`. Пакет подключён, хост уже на `routerConfig`.
- Статус: open

#### [low] Аргументы `GoRoute` сжаты в одну строку

- Где: `path: '/login',name: AppRoute.login.name`
- Что: после вложенности и уникальных имён такой список плохо ревьюится.
- Статус: open

### Итог

Чекбокс §0.4 «`MaterialApp.router` + конфиг `GoRouter`» по-прежнему открыт. Закрыт только builder редактирования профиля. Пока два маршрута делят `profileEdit`, debug-запуск роутера падает.
