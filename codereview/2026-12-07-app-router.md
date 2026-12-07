# Code review: GoRouter + StatefulShellRoute

Дата: 2026-12-07

> Повторная сверка после вложенности веток — в конце файла, раздел «Повторная сверка». Вердикт первой части ниже описывает дерево до правки.  
Контекст: `lib/src/utils/router/app_router.dart` (курсор на shell), сверка с `nav_shell.dart`, `EChatApp`, `architecture_echat.md` §4.10–§4.11, правило `go-router`. Пакет `go_router` 18.0.1. Предыдущий разбор дерева — `codereview/2026-11-12-app-router.md` (плоский список, дубль имени `profileEdit`).

## Вердикт

**Request changes.** Хост приложения и класс `NavShell` совпадают с контрактом. Дерево `GoRouter` shell не выполняет: chrome не подключён, detail-маршруты лежат соседями корня ветки, профиль не имеет `/profile`, `/groups/create` стоит после `:id`.

Декомпозиция на несколько файлов маршрутов сейчас не нужна. Нужна декомпозиция **страниц**: корень ветки — shell фичи, list/thread — его дети. Файл роутера после этого остаётся одним.

## Что уже совпадает с архитектурой

- `EChatApp` — `ConsumerWidget`, `ref.watch(appRouterProvider)`, `MaterialApp.router`. `ProviderScope` в `main.dart`.
- `@Riverpod(keepAlive: true) class AppRouter`, `build()` не смотрит другие провайдеры — экземпляр `GoRouter` не пересоздаётся на каждый кадр.
- `/login` и `/register` — соседи `StatefulShellRoute`, не вкладки. `initialLocation: '/login'` корректен, пока нет auth-guard.
- Четыре `StatefulShellBranch` в порядке chrome: чаты, группы, профиль, ещё. Имена `AppRoute.*.name` в активном дереве уникальны (дубль `profileEdit` из ревью 2026-11-12 снят).
- `NavShell` сам по себе совпадает с §4.11: `goBranch` + `initialLocation` на повторный тап, `ResponsiveBuilder`, экраны фич не импортирует.

## Findings

### [critical] Оболочка вкладок не попадает в дерево, ключ страницы сбрасывает стек

- Где: `app_router.dart`, `StatefulShellRoute.indexedStack`, `pageBuilder`
- Что: страница shell — `MaterialPage(child: navigationShell, key: ValueKey(state.matchedLocation))`. `NavShell` нигде не создаётся. `pageBuilder` в go_router 18 заменяет `builder`, поэтому bar / rail / sidebar из `nav_shell.dart` не монтируются. Ключ страницы равен `matchedLocation`: переход `/chats` → `/chats/42` и смена вкладки дают новую `Page` в корневом навигаторе. `IndexedStack` веток при этом собирается заново, сохранённый стек и скролл вкладок пропадают. §4.9 и §4.11 требуют `builder: (_, __, navigationShell) => NavShell(navigationShell: navigationShell)`.
- Почему: без стабильной страницы shell пункт roadmap «bar остаётся на `/chats/:id`» невыполним, даже если вложенность маршрутов поправить.
- Статус: fixed
- Исправление: `builder` отдаёт `NavShell`. `pageBuilder` с ключом `matchedLocation` убран.

### [high] Detail — второй корень ветки, а не child

- Где: ветки 0 и 1 — пары соседних `GoRoute` с полными path `/chats` + `/chats/:id`, `/groups` + `/groups/:id` + `/groups/:id/info` + `/groups/create`
- Что: §4.11 прямо запрещает эту форму. Иерархия go_router — поле `routes`, не слэши в `path`. Соседние шаблоны матчятся одной страницей: `go('/chats/42')` подменяет стек ветки, под перепиской нет списка, `pop` не возвращает на `/chats`. Builders — `const ChatThreadScreen()` / `const GroupThreadScreen()` / `const GroupInfoScreen()`: `state.pathParameters['id']` никуда не передаётся. Пустые `chats_shell_screen.dart` и `groups_shell_screen.dart` в конфиг не входят; маршрут ведёт на листовые экраны, которые по §4.3 должен собирать shell фичи.
- Почему: master–detail (phone — смена child, tablet/desktop — `TwoPane`) живёт в `ChatsShellScreen` / `GroupsShellScreen`. Пока route создаёт list и thread по отдельности, shell фичи некуда вставить без второй перестройки дерева.
- Статус: fixed
- Исправление: корень ветки — `ChatsShellScreen` / `GroupsShellScreen`, `:id` вложен в `routes` и передаёт id в shell. `ChatListScreen` и `ChatThreadScreen` больше не являются `GoRoute`.
- Направление фикса: у ветки один корневой `GoRoute`. Дальше вложенность:

```dart
GoRoute(
  path: '/chats',
  builder: (_, __) => const ChatsShellScreen(),
  routes: [
    GoRoute(
      path: ':id',
      builder: (_, state) => ChatsShellScreen(
        selectedChatId: state.pathParameters['id'],
      ),
    ),
  ],
)
```

Группы — тот же корень `/groups` → `GroupsShellScreen`. Статический `create` объявить в `routes` **выше** `:id`. `info` — child у `:id`, `groupId: state.pathParameters['id']!`.

### [high] `/groups/create` объявлен после `/groups/:id`

- Где: ветка Groups, порядок `GoRoute` внутри `StatefulShellBranch.routes`
- Что: шаблон `/groups/:id` стоит раньше `/groups/create`. Сегмент `create` подходит под параметр. §4.11: статический сегмент выше `:id`, иначе location создания группы открывает тред с id `create`. Сейчас это ещё и отдельный корень, не child `/groups`.
- Почему: deep link и кнопка «создать группу» попадут в переписку. После вложения маршрутов ошибка сохранится, если порядок `routes` оставить тем же.
- Статус: fixed
- Исправление: в `routes` корня `/groups` сначала `create`, затем `:id`, у `:id` child `info` с `groupId`.

### [high] Ветка Profile не имеет корня `/profile`

- Где: ветка 2 — `/profile/edit` → `EditProfileScreen`, `/profile/view` → `ProfileView`. Импорт `profile_view.dart`. Класс `ProfileScreen` в `profile_screen.dart` в роутер не входит.
- Что: начальный location ветки — первый `GoRoute`, то есть тап «Профиль» открывает редактирование. `/profile` нет. `/profile/view` — второй корень той же ветки; `ProfileView` объявлен как `ConsumerWidget` и висит на маршруте. По `file-naming` и §4.10 route ведёт на smart `*_screen.dart`, view получает props от screen. Карта §4.11: корень `/profile` → `ProfileScreen`, child `edit` → `EditProfileScreen`.
- Почему: индекс 2 chrome и path вкладки расходятся. Dumb/Consumer view на route нельзя будет обернуть shell профиля, не выкинув маршрут.
- Статус: fixed
- Исправление: корень `/profile` → `ProfileScreen`, child `edit` → `EditProfileScreen`. `AppRoute.profileView` и маршрут `/profile/view` убраны. `ProfileView` в `ProfileScreen` пока не встроен (view по-прежнему `ConsumerWidget`).

### [medium] В конфиге оставлен закомментированный плоский дубль

- Где: `app_router.dart`, блок комментария перед `StatefulShellRoute`
- Что: те же path (`/chats`, `/chats/:id`, профиль, группы) второй раз, уже как top-level `GoRoute`. Активное дерево их перекрывает, комментарий описывает отвергнутую форму из ревью 2026-11-12.
- Почему: при правке вложенности легко раскомментировать старый список и снова получить два матча на один path.
- Статус: fixed
- Исправление: закомментированный плоский список удалён вместе с вложенностью веток.

### [medium] Нет `errorBuilder`

- Где: конструктор `GoRouter`
- Что: `/`, опечатка и любой path вне таблицы попадают на error screen пакета. `/more` уже зарегистрирован (пункт ревью 2026-11-12 закрыт маршрутом).
- Почему: deep link с холодного старта не на теме приложения.
- Статус: open
- Направление фикса: короткий экран «маршрут не найден» в `errorBuilder`, без логики фич и без второго роутера.

### [low] Dartdoc описывает ещё не подключённый пакет

- Где: комментарий над `AppRoute`
- Что: текст «заготовка» и «после добавления `go_router`». Пакет подключён, `MaterialApp.router` уже в `app.dart`, shell в коде есть.
- Статус: open
- Направление фикса: контракт файла — keepAlive `GoRouter`, auth снаружи, четыре ветки, имена из `AppRoute` уникальны. `redirect` пометить следующим пунктом.

### [low] Аргументы `GoRoute` сжаты в одну строку

- Где: `path: '/login',name: AppRoute.login.name,  builder:`
- Что: после вложенности `routes` такой список не ревьюится.
- Статус: open
- Направление фикса: один аргумент на строку в том же изменении, что и дерево.

## Вне scope

- `redirect` / `refreshListenable` — фаза Auth (§4.10 шаг 4). Пока guard нет, `initialLocation: '/login'` корректен. Когда в `build()` появится сессия, не `ref.watch` её напрямую: новый `GoRouter` сбросит стек. Реакция на login/logout — `ref.listen` + `router.refresh()`.
- `theme_screen.dart` и `language_screen.dart` пустые. Ветку `/more` ими не расширять, пока нет smart-экрана. Потом — child корня `/more` (`theme`, `language`), не пятая вкладка.
- Баннер ошибок в `MaterialApp.router.builder` — §10.5.
- Провайдер роутера в `app_router.dart`, а не в `utils/providers/app_router_provider.dart`. §4.10 это разрешает. Расхождение с деревом каталогов в §5 — отдельная правка документации, не этого diff.

## Декомпозиция

Файл `app_router.dart` короткий. Дробить его на `chats_branch.dart` / `groups_branch.dart` рано: баг в форме дерева, а не в длине. Пять файлов размажут ту же ошибку.

Три шага, каждый компилируется отдельно.

### Шаг 1. Дерево в одном `app_router.dart`

Один список маршрутов внутри `build()` (или `final appRoutes` в том же файле):

| Ветка | Корень | Дети `routes` |
| --- | --- | --- |
| 0 | `/chats` → `ChatsShellScreen()` | `:id` → `ChatsShellScreen(selectedChatId:)` |
| 1 | `/groups` → `GroupsShellScreen()` | `create` → `CreateGroupScreen`; `:id` → `GroupsShellScreen(selectedGroupId:)`; у `:id` child `info` → `GroupInfoScreen(groupId:)` |
| 2 | `/profile` → `ProfileScreen` | `edit` → `EditProfileScreen` |
| 3 | `/more` → `MoreScreen` | пока нет |

`builder` shell → `NavShell`. Закомментированный плоский список удалить. `ChatListScreen` и `ChatThreadScreen` из `GoRoute` убрать.

### Шаг 2. Shell фичи — единственная страница ветки

Файлы `chats_shell_screen.dart` и `groups_shell_screen.dart` сейчас пустые. Это и есть недостающий слой, не новый пакет маршрутов.

- `ChatsShellScreen({String? selectedChatId})` — smart. Phone: без id список, с id переписка. Tablet/desktop: `TwoPane`. List и thread остаются экранами/view фичи и получают props от shell, не от `GoRouter`.
- `GroupsShellScreen` — тот же контракт. `CreateGroupScreen` и `GroupInfoScreen` остаются отдельными страницами стека ветки (они не колонка `TwoPane`).
- `ProfileScreen` становится корнем вкладки. `ProfileView` перестаёт быть route.

Пока shell — заглушка с optional id, роутер уже можно собрать и проверить: chrome на `/login` отсутствует, на `/chats/42` bar остаётся, `pop` возвращает на `/chats`, `/groups/create` не открывает тред.

### Шаг 3. Файлы веток — когда появится второй уровень `/more` и auth

Имеет смысл вынести ветки, когда у `/more` будут `theme` и `language`, а у `GoRouter` — `redirect`. Тогда:

- `app_router.dart` — провайдер, `redirect`, `errorBuilder`, сборка четырёх веток;
- `lib/src/utils/router/branches/<feature>_branch.dart` — функция `StatefulShellBranch chatsBranch()`.

Экраны фич по-прежнему не владеют `GoRouter`. Отдельные деревья phone/tablet и `parentNavigatorKey` у треда не заводить: chrome должен оставаться снаружи навигатора ветки (§4.11).

## Итог по roadmap §0.4

`MaterialApp.router` и keepAlive-провайдер закрыты. Пункты «`StatefulShellRoute` + `NavShell`» и «detail внутри ветки» в коде начаты и не закрыты: shell-route есть, контракт §4.11 не выполнен. `redirect` по-прежнему следующий, не этот.

---

## Повторная сверка

Дата: 2026-12-07, после правки пунктов 2–4. Проверено `RouteConfiguration.findMatch` на живом `appRouterProvider` (`test/src/utils/router/app_router_test.dart`, 7 тестов).

### Вердикт

**Approve with comments.** Форма дерева §4.11 выполнена. Пункты 2, 3 и 4 закрыты не только чтением файла: матчер go_router 18.0.1 подтверждает стек, порядок `create` и корень профиля.

### Что матчер подтвердил

| Location | fullPath | Имена в матче | Параметры |
| --- | --- | --- | --- |
| `/login`, `/register` | тот же path | одно имя, без `ShellRouteMatch` | — |
| `/chats/42` | `/chats/:id` | `chats`, `chatThread` | `id=42` |
| `/groups/create` | `/groups/create` | `groups`, `createGroup` | пусто |
| `/groups/42/info` | `/groups/:id/info` | `groups`, `groupThread`, `groupInfo` | `id=42` |
| `/profile` | `/profile` | `profile` | — |
| `/profile/edit` | `/profile/edit` | `profile`, `profileEdit` | — |
| `/profile/view`, `/` | ошибка матча | — | — |

Родитель остаётся в матче вместе с child, поэтому `pop` с треда и с info возвращает на предыдущую страницу той же ветки. `create` не становится id. Имена `AppRoute` уникальны: `GoRouter` в debug создаётся. `builder` shell по-прежнему отдаёт `NavShell`, ключа `matchedLocation` нет.

### Findings

#### [medium] Холодный старт открывает `/chats`, не `/login`

- Где: `app_router.dart`, `initialLocation: '/chats'`
- Что: guard ещё нет. Стартовый location сразу попадает в `StatefulShellRoute`, `NavShell` монтируется до входа. В первой части этого ревью и в §4.10 до появления `redirect` стартом был `/login`.
- Почему: экран входа достижим только явным переходом. Сценарий «неавторизованный открывает приложение → `/login` без chrome» сейчас не выполняется.
- Статус: open
- Направление фикса: вернуть `initialLocation: '/login'` до auth-guard либо сразу добавить `redirect`, который без сессии уводит с вкладок на `/login`.

#### [medium] Shell фичи не смотрит breakpoint

- Где: `chats_shell_screen.dart`, `groups_shell_screen.dart`
- Что: id из маршрута доходит до `ChatThreadScreen` / `GroupThreadScreen`. На любой ширине shell показывает одну колонку: список или тред. `lib/src/shared/layouts/two_pane.dart` пустой, поэтому `TwoPane` из §4.3 сюда не подключён.
- Почему: на tablet/desktop список уезжает, когда открыт `:id`. Контракт маршрута при этом уже верный: менять дерево снова не нужно, меняется только `build` shell.
- Статус: open
- Направление фикса: когда появится `TwoPane`, shell по `appBreakpointProvider` оставляет список в первой колонке и кладёт тред во вторую. На phone оставить текущую развилку.

#### [medium] Нет `errorBuilder`

- Где: конструктор `GoRouter`. Матч `/` и `/profile/view` возвращает ошибку.
- Что: без своего `errorBuilder` эти location показывают error screen пакета.
- Статус: open
- Направление фикса: экран «маршрут не найден» без логики фич.

#### [low] Dartdoc над `AppRoute` описывает неподключённый пакет

- Где: комментарий в `app_router.dart`
- Что: текст «заготовка» и «после добавления `go_router`». Пакет подключён, дерево и `NavShell` уже в этом файле.
- Статус: open

### Итог повторной сверки

Пункты roadmap «shell + четыре ветки» и «detail внутри ветки» по path закрыты. Не закрыты старт без auth, широкая раскладка shell и `errorBuilder`. `redirect` по-прежнему фаза Auth. Файл роутера дробить не нужно.
