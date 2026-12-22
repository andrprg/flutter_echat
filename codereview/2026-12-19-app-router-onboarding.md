# Ревью: маршруты Loading и Introduce в `app_router.dart`

Дата: 2026-12-19  
Контекст: сверка правки роутера после замечания «рядом» из `2026-12-19-loading-screen-view.md`.  
Файлы:

- `lib/src/utils/router/app_router.dart`
- `lib/src/features/onboarding/presentation/introduce/introduce_screen.dart` (заглушка, на которую ведёт новый маршрут)
- смежно: `loading_screen.dart`, `test/src/utils/router/app_router_test.dart`

Сверялись с `docs/roadmap.md` §2.1, правилом `go-router`, `AppRoute` и предыдущим логом loading.

Analyzer по `app_router.dart`, `introduce_screen.dart`, `loading_screen.dart`: замечаний нет.  
`flutter test test/src/utils/router/app_router_test.dart`: 6 passed, 1 failed — стартовый path.

## Вердикт

Дерево роутера для холодного старта собрано: `/loading` и `/introduce` — top-level маршруты вне shell, имена совпадают с `AppRoute`, `initialLocation` — `/loading`. `goNamed('introduce')` и `goNamed('login')` теперь находят экраны.

Поток Loading → Introduce/Login всё ещё не закрыт: `LoadingScreen` вызывает `context.go(destination?.name ?? '/')`. Имя `'introduce'` / `'login'` — не path. Тест роутера ждёт стартовый `/chats` и падает на фактическом `/loading`.

## Что совпадает с контрактом

- Импорты `LoadingScreen` и `IntroduceScreen` в конфиге роутера.
- `GoRoute(path: '/loading', name: AppRoute.loading.name)` и то же для `introduce`.
- Оба маршрута стоят рядом с `/login` и `/register`, до `StatefulShellRoute` — без bottom bar / rail.
- `initialLocation: '/loading'` по roadmap §2.1 (пока нет auth-guard 2.7).
- Имена `loading` и `introduce` уникальны: `GoRouter` в тесте создаётся.

## Findings

### [high] Splash навигирует именем маршрута, не path и не `goNamed`

- Где: `lib/src/features/onboarding/presentation/loading/loading_screen.dart` — `context.go(destination?.name ?? '/')`
- Что: после Done контроллер выставляет `AppRoute.introduce` или `AppRoute.login`. `name` даёт `'introduce'` / `'login'`. В дереве пути — `'/introduce'` и `'/login'`. Fallback `'/'` по-прежнему не матчится.
- Почему: маршруты в роутере уже есть, но текущий вызов из Loading до них не доходит. Холодный старт откроет splash и останется на нём (или покажет error screen go_router).
- Решение: `context.goNamed(destination.name)` (либо `context.go` с path `'/introduce'` / `'/login'`).
- Статус: open

### [medium] Тест стартового location устарел; новых маршрутов в покрытии нет

- Где: `test/src/utils/router/app_router_test.dart` — `expect(..., '/chats')`
- Что: после смены `initialLocation` фактический path — `/loading`. Прогон: `Expected: '/chats' Actual: '/loading'`. Отдельных проверок `/loading` и `/introduce` (матч, имя, отсутствие `ShellRouteMatch`) нет. Тест `/login` и `/register` вне shell их не включает.
- Почему: регрессия стартового маршрута сейчас ловится только этим устаревшим assert; контракт «onboarding вне shell» тестом не закреплён.
- Решение: ожидать `/loading`; добавить `/loading` и `/introduce` в проверку маршрутов вне shell.
- Статус: fixed
- Исправление: стартовый path — `/loading`; `/loading` и `/introduce` входят в проверку маршрутов вне shell. `flutter test test/src/utils/router/app_router_test.dart` — 7 passed.

### [low] `IntroduceScreen` — заглушка

- Где: `lib/src/features/onboarding/presentation/introduce/introduce_screen.dart`
- Что: `Scaffold` с текстом `Introduce`. `introduce_view.dart` и `introduce_controller.dart` пустые. В конце файла нет перевода строки.
- Почему: маршрут открывается, карусель и запись `onboardingSeen` ещё не подключены. Для проводки роутера этого достаточно; поток Introduce → Login из roadmap §2.1 ещё впереди.
- Статус: open

### [info] Карта «вне shell» в architecture не перечисляет onboarding

- Где: `docs/architecture_echat.md` §4.10 — список `/login`, `/register`, `/signup/profile`
- Что: `/loading` и `/introduce` в этом списке нет, хотя оба экрана без chrome.
- Почему: документация отстаёт от текущего дерева; на работу роутера не влияет.
- Статус: open

## Связь с прошлым ревью

Пункт «Маршруты Loading и Introduce не подключены» в `2026-12-19-loading-screen-view.md` закрыт этой правкой `app_router.dart`. Остальной список loading screen/view без изменений.
