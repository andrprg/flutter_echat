# Roadmap — E-Chat (flutter_echat)

План разработки мессенджера по UI-киту [Figma E-Chat](https://www.figma.com/design/Do69JP5vfRzBNw3OO2jRHH/Chatting-App-UI-Kit-Design-_-E-Chat-_-Figma--Community-), архитектуре [architecture_echat.md](./architecture_echat.md) и схеме [firebase-database.md](./firebase-database.md).

**Целевые форм-факторы:** phone · tablet (≥600 dp) · desktop / wide (≥1024 dp: Windows, macOS, Linux, web).

**UI-паттерн:** smart / dumb ([architecture_echat.md §3](./architecture_echat.md#3-умный--глупый-компонент)) — один Notifier на подфичу-экран, разные layout-композиции глупых виджетов. Master–detail (list + thread на desktop): smart-shell компонует dumb из разных подпапок ([§4.3](./architecture_echat.md#43-masterdetail-chats--groups)).

**Навигация:** только [`go_router`](https://pub.dev/packages/go_router) — `StatefulShellRoute`, `redirect`, deep links; не `auto_route` / ручной `Navigator` для feature-маршрутов.

**Ошибки:** все через sealed `Failure` ([architecture_echat.md §10](./architecture_echat.md#10-ошибки-и-result)); `String` / `Option<String>` для ошибок не используются — только `Failure.displayMessage`.

**Легенда:** `[ ]` — не начато · `[~]` — в работе · `[x]` — готово

**Статус на 2026-12-24:** фаза 0 почти закрыта (роутер + adaptive shell + design tokens/widgets). Фаза 1.1–1.3 — Firebase подключён (Android / web / Windows); rules/indexes Firestore + RTDB задеплоены; Storage (Console / rules) отложен. 1.4 — `firebaseAuthProvider`, `firestoreProvider`, `FirestorePaths` готовы; в `lib/` нет `firebaseDatabaseProvider` (пакет `firebase_database` в `pubspec` есть) и нет `firebaseStorageProvider`. **MVP без Cloud Functions / Blaze** — агрегаты (`userSettings`, `lastMessage`, `unreadCount`) и in-app уведомления делает клиент; CF — опциональный backlog (фаза 9). Фаза 2 — **Loading готов** (UI Start/Middle/Done, smart/dumb, чтение `onboardingSeen`, маршрут `/loading`, wide-размеры). Introduce: маршрут `/introduce`, заглушка `IntroduceScreen`, готовы `TIntroducePageIndicator` (тест + Widgetbook), арт `introduceArt1…4` light/dark и справочник `introduce_steps.dart`; готов `introduce_state.dart`; `introduce_view` / `controller` пустые; запись `onboardingSeen` Introduce ещё не вызывает. Auth — заглушки login/register, пустые файлы domain/data. Фазы 3–5 — каркас маршрутов и пустые `*_screen` без domain/data и без `TwoPane` в shell.

---

## Обзор фаз

| Фаза | Название                         | Результат                                                          |
| ---- | -------------------------------- | ------------------------------------------------------------------ |
| 0    | Фундамент                        | Структура, стек, adaptive shell, smart/dumb каркас                 |
| 1    | Firebase & Core                  | Firebase, core, rules под клиентские агрегаты (без CF)             |
| 2    | Auth & Onboarding                | Splash → Login → Profile setup (все ширины)                  |
| 3    | Chats MVP                        | Список + переписка 1:1; phone stack / tablet–desktop master–detail |
| 4    | Groups                           | Группы + split view на wide                                        |
| 5    | Profile & More                   | Профиль, настройки; constrained layout на desktop                  |
| 6    | Расширения                       | Звонки, in-app notify, typing, медиа, block/report                 |
| 7    | Adaptive polish & multi-platform | Desktop chrome, keyboard, resize, golden по breakpoints            |
| 8    | Релиз                            | Тесты, polish, store / desktop distribuция                         |
| 9    | Backlog                          | Cloud Functions, FCM background, COMING SOON из Figma              |

---

## Фаза 0 — Фундамент

**Цель:** подготовить репозиторий и каркас приложения без бизнес-логики, сразу с adaptive и smart/dumb.

### 0.1. Зависимости и codegen

- [x] Добавить в `pubspec.yaml`: `flutter_riverpod`, riverpod_annotation, `freezed_annotation`, `json_annotation`, `fpdart`
- [x] Добавить в `pubspec.yaml`: `go_router`
- [x] Dev: riverpod_generator, `freezed`, `build_runner`, `json_serializable`, `riverpod_lint` (≥3.1; **без** `custom_lint`)
- [x] Добавить правила в cursor (в т.ч. `go-router.mdc`)
- [x] Настроить `analysis_options.yaml`: `plugins: riverpod_lint: <version>` + exclude `*.g.dart` / `*.freezed.dart` ([analysis-options-riverpod-lint.md](./analysis-options-riverpod-lint.md))
- [x] Проверить: `dart run build_runner build --delete-conflicting-outputs`
- [x] Включить desktop targets: `flutter create --platforms=windows,macos,linux` (по необходимости) + web

### 0.2. Структура `lib/`

- [x] Создать `lib/src/app.dart` и каркас `lib/src/utils/`
- [x] Создать `lib/src/utils/constants/` — цвета, размеры, breakpoints
- [x] Создать `lib/src/utils/theme/` + `widget_themes/` (`TAppTheme`)
- [x] Создать `lib/src/utils/providers/` — `appBreakpointProvider` + `ResponsiveBuilder`
- [x] Создать `lib/src/utils/router/` — конфиг `go_router` + shell
- [x] Создать `lib/src/utils/exceptions/failures.dart` (Freezed sealed `Failure`)
- [x] Создать `lib/src/shared/widgets/` (dumb) и `lib/src/shared/layouts/` (`TwoPane`, `MaxWidthBox`; `ThreePane` — пустой файл)
- [x] Создать папки features: `onboarding`, `auth`, `chats`, `groups`, `profile`, `more`
- [x] В каждом feature presentation: соглашение `*_screen.dart` (smart) + `*_view.dart` (dumb) — файлы-заглушки есть

### 0.3. UI / Design system (dumb)

- [x] Перенести цвета E-Chat из Figma (Blue `#1565C0`, Light Blue `#40C4FF`, …)
- [x] Подключить шрифт **Roboto** (локальные ассеты `assets/fonts/`)

- [~] Базовые **dumb**-компоненты: есть `TButtonWidget`, `TAvatarWidget`, nav chrome (`TBottomNavBar` / rail / sidebar), `TLogo`, `TErrorView`, `TAsyncValueWidget`; отдельных `TTextField` / `TAppBar` как виджетов ещё нет (тема полей/AppBar — да)

- [x] Тема Light / Dark (`TAppTheme` + `widget_themes` по макету)
- [x] Density / spacing tokens с учётом desktop (`TSizes` pane widths, `maxContentWidth`) — [layouts-tablet-desktop.md](./layouts-tablet-desktop.md), [mockups](./mockups/echat-tablet-desktop.html), [coverage](./mockups/coverage-vs-figma.md)

### 0.4. Навигация и adaptive shell

- [x] Выбран router: `**go_router**` (не `auto_route`) — правило `.cursor/rules/go-router.mdc`
- [x] `MaterialApp.router` + конфиг `GoRouter` в `lib/src/utils/router/app_router.dart`
- [x] **Phone:** `StatefulShellRoute` + нижняя навигация — Chats | Groups | Profile | More (`TBottomNavBar`)
- [x] **Tablet / Desktop:** Shell с `NavigationRail` / sidebar (те же 4 раздела) — `TNavigationRail` / `TNavigationSidebar`
- [x] Общие маршруты; shell выбирает chrome по `appBreakpointProvider` (`nav_shell.dart` + `ResponsiveBuilder`)

- [~] Заготовка master–detail слота для `/chats` и `/groups`: маршруты + `ChatsShellScreen` / `GroupsShellScreen` есть; пока phone-stack (list **или** thread), `TwoPane` в shell ещё не подключён ([architecture_echat.md §4.3](./architecture_echat.md#43-masterdetail-chats--groups))
  - Auth `redirect` — не в фазе 0: см. **2.7** (нужен Firebase / `currentUserProvider`)

### 0.5. Конвенции smart / dumb

- [x] Документировать в коде/README feature: smart не содержит тяжёлую вёрстку; dumb не импортирует Riverpod
- [x] Пример-эталон: один screen + view (например, заглушка ChatList)

- [~] Для wide master–detail: `TwoPane` + smart-shell заготовки есть; эталонной сборки list+thread в одной wide-раскладке ещё нет (см. [architecture_echat.md §4.3](./architecture_echat.md#43-masterdetail-chats--groups))

---

## Фаза 1 — Firebase & Core

**Цель:** Firebase работает, rules задеплоены, core ready. Cloud Functions и Blaze **не обязательны** для MVP.

> Инструкции: [firebase-flutter-connect.md](./firebase-flutter-connect.md), [firebase-setup.md](./firebase-setup.md), [firebase-events.md](./firebase-events.md)

### 1.1. Подключение Flutter

- [x] `flutterfire configure` (Android + web + Windows; см. [firebase-flutter-connect.md](./firebase-flutter-connect.md))
- [x] `ProviderScope` + `Firebase.initializeApp` в `main.dart`; `firebase_core` в `pubspec`; `lib/firebase_options.dart`
- [x] Android: Google Services plugin, `minSdk 23`, `google-services.json`
- [x] Desktop/web: web + Windows в `firebase_options`; ограничения Windows / fallback задокументированы в [firebase-flutter-connect.md §2.5 / §8](./firebase-flutter-connect.md)

### 1.2. Firebase Console

- [x] Создать проект Firebase (`flutter-echat-e1a52`)
- [x] Включить **Authentication → Email/Password**
- [x] Создать **Firestore** (production mode)
- [x] Создать **Realtime Database**
- [ ] Создать **Storage**

### 1.3. Rules & indexes

- [x] `firebase/firestore.rules` — по [firebase-setup.md](./firebase-setup.md)
- [x] `firebase/firestore.indexes.json`
- [x] `firebase/database.rules.json` (`/status`, `/typing`)
- [ ] `firebase/storage.rules` — отложено (Storage в Console ещё не создан)
- [x] `firebase deploy --only firestore:rules,firestore:indexes,database`
- [x] **Адаптировать rules под клиент (без CF):** участник чата может обновлять `chats.lastMessage` / `lastMessageAt` при отправке; участник может инкрементировать `members/{peerId}.unreadCount` и сбрасывать свой `unreadCount` при прочтении; `notifications` — create только себе (или только in-app без этой коллекции на MVP). Убрать комментарии «только через Cloud Functions» там, где логика переехала на клиент. Задеплоить rules.

### 1.4. Core providers

- [x] `@Riverpod(keepAlive)` — `firebaseAuthProvider`
- [x] `@Riverpod(keepAlive)` — `firestoreProvider`
- [ ] `@Riverpod(keepAlive)` — `firebaseDatabaseProvider` — в `pubspec` есть `firebase_database`, провайдера в `lib/src/utils/providers/` нет
- [ ] `@Riverpod(keepAlive)` — `firebaseStorageProvider`
- [x] `FirestorePaths` — константы коллекций ([firebase-database.md §4](./firebase-database.md))

### 1.5. Решение MVP: агрегаты на клиенте

> **Не** инициализировать / деплоить `functions/`, **не** требовать Blaze. Клиент пишет агрегаты; ограничение — полями в rules (п. 1.3) + проверками в DataSource. Реализация контрактов — в фичах: `userSettings` → **2.5**; `sendMessage` / mark-as-read → **3.1** / **3.4**. Серверные триггеры — фаза 9.

---

## Фаза 2 — Auth & Onboarding

**Цель:** пользователь проходит путь из Figma: Loading → Introduce → Login/Sign Up → User Information → Security setup. На wide — центрированные формы (`MaxWidthBox`), без дублирования логики.

### 2.1. Feature `onboarding`

#### Loading (_Start / _Middle / _Done)

Splash при холодном старте (Figma: **Loading _ Start**, **Loading _ Middle**, **Loading _ Done**). Вне shell (`nav_shell`); `initialLocation` роутера — `/loading` (пока auth guard 2.7 не перехватит иначе).

- [x] **UI по макету** — макеты [design_kimi](./design_kimi/README.md) #7e / Figma `Loading _ Start|Middle|Done` (без progress bar):
  - **Start** — только `TLogo.mark` по центру, приглушённая яркость (phone **88** / wide **120**)
  - **Middle** — тот же знак в полную яркость бренда (анимация появления)
  - **Done** — `TLogo.full` (`logo_echat_light/dark.svg`; в коде ширина phone **118** / wide **141**, это высота **40** / **48** при пропорции SVG), крупный контур-пузырь со слоганом «Оставайтесь на связи / Общайтесь в E-Chat», снизу `Версия …` (`package_info_plus` / `versionProvider`)
- [x] **Smart / dumb** — подпапка `presentation/loading/`:
  - `LoadingScreen` (smart) — `ref.watch` контроллера, размер логотипа по breakpoint, навигация после Done
  - `LoadingView` (dumb) — props: фаза (`start` / `middle` / `done`) / версия / размер логотипа; без Riverpod / prefs / router
  - `LoadingController` + `LoadingState` — один Notifier на все ширины; таймлайн Start→Middle→Done (`LoadingTimings`)
  - Shared: `TLogo.mark` (Start/Middle) и `TLogo.full` (Done); слоган/пузырь — SVG в dumb `LoadingView`
- [x] **`SharedPreferences.onboardingSeen`** — локальный флаг (не Firebase; см. [firebase-database.md §12](./firebase-database.md)):
  - при старте Loading **читает** флаг через `OnboardingRepository` → `OnboardingLocalDataSource` / `LocalStorage` (не из UI)
  - Loading **не** пишет `onboardingSeen` — запись есть в `OnboardingRepository.setOnboardingSeen`, вызовет Introduce
  - после **Done**: `onboardingSeen == false` → `/introduce`; `true` → `/login` (далее redirect 2.7: сессия / профиль → `/chats` или profile setup)
- [x] **Маршрут** — `AppRoute.loading` → `/loading` в `app_router.dart`; `initialLocation` — `/loading`; cold start проходит Loading, затем ветвление по флагу
- [x] **Wide** — та же `LoadingView`; smart передаёт размеры: Start/Middle — знак phone **88** / wide **120**; Done — `TLogo.full` ширина phone **118** / wide **141**. Отдельного desktop Loading нет. Tablet и desktop совпадают
- [x] **Ограничения** — без Firebase на этом экране; без bottom bar / rail; минимальная длительность Start→Done (`LoadingTimings`); версия при сбое — `—`, флаг при сбое чтения — `false`

#### Introduce (после Loading)

Карусель из 4 шагов после Loading, если `onboardingSeen == false`. Вне shell. Две композиции по [design_kimi](./design_kimi/README.md) #8: phone full-bleed и wide (tablet = desktop). Отдельных view «для tablet/desktop» нет. См. [architecture_echat.md §5.1](./architecture_echat.md#51-onboarding-phone-и-wide). Разбор решений — [codereview/learn/2026-12-22-onboarding-introduce-architecture.md](../codereview/learn/2026-12-22-onboarding-introduce-architecture.md).

Папка: `lib/src/features/onboarding/presentation/introduce/`. Domain/data онбординга уже готовы: Introduce только вызывает `OnboardingRepository.setOnboardingSeen()`. Loading флаг не пишет.

**Уже готово рядом с экраном**

- [x] Маршрут `AppRoute.introduce` → `/introduce`; Loading после Done ведёт сюда, если флаг `false`
- [x] `OnboardingRepository.setOnboardingSeen()` → `Either<Failure, Unit>`
- [x] `MaxWidthBox`, `TSizes.maxOnboardingWidth` (440), `TButtonWidget`
- [x] Ассеты: Figma `introduce_1…4.svg` и арт kimi `introduce_art_1…4_{light,dark}.svg`; пути в `TImages`. `introduce_5` — intro уведомлений, в карусель не входит
- [x] `widgets/t_introduce_page_indicator.dart` — dumb `TIntroducePageIndicator` (`count`, `index`); тест `test/.../t_introduce_page_indicator_test.dart`; use case в Widgetbook
- [x] `introduce_steps.dart` — `IntroduceStep` / `IntroduceSteps.all`: 4 слайда, тексты RU как в kimi, арт `TImages.introduceArt*` light/dark; `count` / `lastIndex` от `all.length`

**Кнопки Introduce** (макет [design_kimi](./design_kimi/README.md) #8; в исходном ките Figma «Get started» был на каждом кадре и дублировал Skip)

- [x] «Начать» / Get started — только на шаге 4, не на каждом слайде
- [x] Wide: шаги 1–3 — «Пропустить» + pill «Далее»; шаг 4 — pill «Начать»
- [x] «Далее» на шаге 4 скрывается: её место занимает «Начать»

Рабочее правило: **«Пропустить»** (шаги 1–3) и **«Начать»** (шаг 4) → `complete()`; **«Далее»** на шагах 1–3 → следующий слайд. Каждое нажатие Next флаг не пишет.

**Порядок реализации**

- [x] **`introduce_steps.dart`** — presentation-справочник, не domain entity:
  - `IntroduceStep`: `title`, `body`, `artLight`, `artDark`, `artFor(isDark:)`
  - `IntroduceSteps.all` — 4 слайда (групповые чаты, звонки, шифрование, кроссплатформа); тексты RU как в kimi
  - `count` / `lastIndex`; арт — `TImages.introduceArt*` (либо один `imageAsset` на Figma SVG)
- [x] **`introduce_state.dart`** — снимок для `Notifier` (Freezed по желанию, как у Loading):
  - поля: `pageIndex`, `isCompleting`, `error` (`Failure?`), `completed`
  - старт: `0`, `false`, `null`, `false`
  - getter’ы: `isLastPage`, `readyToNavigate`
  - не класть контент шагов, `IntroduceLayout`, `PageController`, breakpoint, `onboardingSeen`
- [ ] **`introduce_controller.dart`** — один `@riverpod` `Notifier` на все ширины:
  - `next()` — шаги 1–3: `pageIndex + 1`; на шаге 4 «Далее» нет
  - `setPage(index)` — свайп `PageView`
  - `complete()` — `isCompleting`, `setOnboardingSeen()`, успех → `completed: true`, ошибка → `Failure` в state, `completed` остаётся `false`
  - повторный `complete()` при `isCompleting` / `completed` игнорировать
  - controller не знает layout и тексты слайдов; знает только `IntroduceSteps.count`
- [ ] **Каркас `introduce_view.dart`** — dumb `StatefulWidget` (`PageController` внутри):
  - props: `layout`, `pageIndex`, `isCompleting`, `onNext`, `onSkip`, `onGetStarted`, `onPageChanged`
  - «Далее» только вызывает `onNext`; индекс — из props, после rebuild `animateToPage`
  - без Riverpod, `AppBreakpoint`, repository, `MaxWidthBox`
- [ ] **`introduce_screen.dart`** — smart:
  - `watch` controller + `appBreakpointProvider`
  - `phone` → `IntroduceLayout.phone`; `tablet || desktop` → `wide`
  - колбэки → `next` / `setPage` / `complete`
  - `completed` → `context.goNamed(login)` (как Loading: listen + проверка текущего снимка, переход после кадра)
  - ошибка записи: `Failure.displayMessage`; целевой путь — `errorBannerProvider`, хост баннера в `EChatApp` ещё не подключён
- [ ] **Wide** — тот же view и controller; smart оборачивает view в `MaxWidthBox(maxWidth: TSizes.maxOnboardingWidth)`. Поворот / resize не сбрасывает `pageIndex`
- [ ] **UI phone** — full-bleed: `PageView` (арт scale 0.85, title, body), волна `primary-container`, `TIntroducePageIndicator`; шаги 1–3 — «Пропустить» / круглая «Далее»; шаг 4 — `TButtonWidget` «Начать»
- [ ] **UI wide** — колонка: арт scale 1, точки, title, body; шаги 1–3 — «Пропустить» + pill «Далее»; шаг 4 — pill «Начать» (`TButtonWidget`)
- [ ] При `isCompleting` кнопки завершения неактивны; после ошибки пользователь остаётся на том же слайде и может повторить
- [ ] **Тесты** — зеркало `test/src/features/onboarding/presentation/introduce/`:
  - `introduce_steps` — 4 шага, непустые поля, пути ассетов
  - controller — `next` в границах `0…3`, Skip/`complete` пишут флаг, ошибка записи не ставит `completed`
  - view — без `ProviderScope`; по `pageIndex` виден нужный заголовок; на шагах 1–3 есть «Далее» / «Пропустить» и нет «Начать»; на шаге 4 есть «Начать»
  - screen — phone/wide; после `completed` уход на `/login`
- [ ] **Сквозной прогон:**
  - первый запуск: Loading → Introduce → шаги или Skip → Login
  - повторный запуск: Loading → Login, Introduce не показывается
  - ошибка записи: остаёмся на Introduce

**Ограничения**

- без Firebase на этом экране; без bottom bar / rail
- presentation не читает `SharedPreferences`
- `PageController` не класть в Riverpod state
- на `/login` уходить только после успешной записи флага
- redirect «уже видели Introduce → `/login`» — рядом с auth guard 2.7, не блокер карусели

### 2.2. Feature `auth` — domain & data

- [ ] Entity: `AuthUser` — пустой файл `auth_user.dart`
- [ ] `AuthRepository` interface → `Either<Failure, T>` — пустой файл
- [ ] `AuthRemoteDataSource` — Firebase Auth (Email/Password) — пустой файл
- [ ] `UserRemoteDataSource` — CRUD `users/{uid}` — в `auth/` файла нет; пустой `user_remote_datasource.dart` лежит в `profile/`
- [ ] DTO: `UserDto` + маппинг в entity — пустой файл
- [ ] `@Riverpod(keepAlive) authRepositoryProvider`

### 2.3. Feature `auth` — Login / Register

- [ ] **Login _ Empty / Typing / Filled** — dumb `LoginView`; smart `LoginScreen`
- [x] **Register** — страница регистрации задокументирована в [architecture_echat.md §3.5](./architecture_echat.md#35-пример-страница-регистрации-auth--register): фича `features/auth/presentation/register/` — `RegisterScreen` (smart) + `RegisterView` (dumb) + `RegisterController` (`@riverpod`) + `RegisterState` (Freezed)
- [x] **Register → Firebase** — поток Email/Password + профиль: [firebase-registration.md](./firebase-registration.md)

- [~] **Register UI** — файлы `register_`* / маршрут `/register` есть; реализация полей и `submit()` → `authRepository.signUp(...)` — нет (экраны-заглушки)

- [ ] Checkbox **Remember me** → `SharedPreferences`

- [~] `LoginController` / `LoginState` / `LoginView` — файлы и маршрут `/login` есть; логика и UI — нет
- [~] Wide: `MaxWidthBox` готов; на login/register ещё не подключён (не full-bleed phone layout)

### 2.4. Feature `auth` — Login

### 2.5. Feature `auth` — User Information

- [ ] **Sign Up _ User Information** — имя + аватар (dumb form)
- [ ] Загрузка аватара → Storage `avatars/{uid}/`
- [ ] Создание `users/{uid}` (displayName, email, eChatPublicId, …)
- [ ] Создание `userSettings/{uid}` с дефолтами **с клиента** в том же flow регистрации (тот же набор полей, что раньше планировался в `onUserCreate`; не Cloud Function)
- [ ] Redirect → Security setup или Home

### 2.6. Feature `security` (локально)

- [ ] **Set Face ID / Touch ID / PIN Security** — UI по Figma; на desktop — PIN (biometrics по платформе)
- [ ] `flutter_secure_storage` — PIN (не в Firestore)
- [ ] Флаги `faceIdEnabled`, `touchIdEnabled`, `pinEnabled` в `users`
- [ ] **Setting _ Notification** — запрос разрешения OS / local notifications (FCM background — фаза 9)
- [ ] Убедиться, что `userSettings/{uid}` уже создан на шаге 2.5; иначе idempotent `set` дефолтов с клиента

### 2.7. Auth guard

- [ ] Stream `authStateChanges` → `@riverpod` `currentUserProvider`
- [ ] `redirect` в `GoRouter` (`app_router.dart`): auth flow — неавторизован → `/login`
- [ ] Router redirect (дополнительно): есть user без profile → `/signup/profile`; полный user на `/login` / `/register` → `/chats`

---

## Фаза 3 — Chats MVP (1:1)

**Цель:** вкладка **Chats** — список, поиск, переписка, добавление друга. Phone: stack (`/chats` → `/chats/:id`). Tablet/Desktop: master–detail — `ChatsShellScreen` компонует `ChatListView` + `ChatThreadView` из разных подпапок в `TwoPane` / `ThreePane` ([architecture_echat.md §4.3](./architecture_echat.md#43-masterdetail-chats--groups)).

### 3.1. Feature `chats` — domain & data

- [ ] Entities: `Chat`, `ChatMember`, `Message`, enums `MessageType`, `MessageStatus`
- [ ] `ChatRepository`: `watchChats`, `watchMessages`, `sendMessage`, `getOrCreateDirectChat`, `markChatRead`
- [ ] DTO: `ChatDto`, `MessageDto`, `MemberDto`
- [ ] `ChatRemoteDataSource` (Firestore): `sendMessage` = одна `WriteBatch` / transaction — `messages/{id}` + `chats/{id}` (`lastMessage`, `lastMessageAt`, `updatedAt`) + `FieldValue.increment` для `members/{peer}.unreadCount` (**без** Cloud Functions; rules — п. 1.3)
- [ ] `markChatRead` в data: сброс своего `members/{uid}.unreadCount` (+ `readBy` у сообщений) с клиента
- [ ] `TypingRemoteDataSource` (RTDB `/typing/{chatId}/{uid}`)
- [ ] `PresenceRemoteDataSource` (RTDB `/status/{uid}`)

### 3.2. Список чатов

- [ ] Подпапка `presentation/chat_list/`: `ChatListView` (dumb) + `ChatListController` + `ChatListState` (Freezed)
- [ ] `ChatListScreen` (smart) — phone full-screen `/chats` и/или маппинг list→props внутри shell
- [ ] `chatListStreamProvider` (`@riverpod Stream<Either<Failure, List<Chat>>>`) + `ChatListController` (AsyncNotifier, данные через `ref.watch` / `ref.listen` на stream-провайдер — без ручного `StreamSubscription` в `build`) — **один** Notifier на все форм-факторы (не отдельный «для desktop»)
- [ ] UI: last message, time, unread — как в Figma **Chats**
- [ ] Pull-to-refresh (phone/tablet); на desktop — refresh action / focus shortcut
- [ ] **Chats _ Click Search** — фильтрация по имени locally
- [ ] **Chats _ Click Add** → меню Add Friend / Create Group
- [ ] `onChatTap` → `context.go('/chats/$id')` (навигация только из smart / shell)

### 3.3. Add Friend

- [ ] **Add Function _ Add Friend** — поиск по eChatPublicId / имени (dumb dialog/page)
- [ ] **Add Friend _ Searching** — debounce query
- [ ] `ContactRepository` + запись `contacts/{ownerId_peerId}`
- [ ] Создание direct chat при первом сообщении
- [ ] Wide: modal/dialog вместо full-screen где уместно

### 3.4. Экран переписки

- [ ] Подпапка `presentation/chat_thread/`: `ChatThreadView` (dumb) + `ChatThreadController(chatId)` + `ChatThreadState`
- [ ] `ChatThreadScreen` (smart) — phone full-screen `/chats/:id` и/или маппинг thread→props внутри shell
- [ ] **Chats _ Conversation** — reverse list; пузырьки incoming/outgoing, timestamp, status (sent/delivered/read) — shared dumb
- [ ] **Conversation _ Typing** — подписка RTDB typing
- [ ] Composer: текст + Send; на desktop — Enter = send, Shift+Enter = newline
- [ ] Optimistic send в `ChatThreadController` → `ChatRepository.sendMessage` (клиентский batch из §3.1)
- [ ] При открытии / фокусе треда — `markChatRead` (сброс своего `members/{uid}.unreadCount` + `readBy`; контракт data — §3.1)
- [ ] Pagination: `limit(40)` + load more
- [ ] Не знать про список чатов и breakpoint внутри dumb-view

### 3.5. Adaptive shell (chats) — master–detail

- [~] `presentation/shell/chats_shell_screen.dart` (SMART): маршруты и `selectedChatId` есть; controllers / `appBreakpointProvider` / `TwoPane` ещё не подключены

- [ ] Собирает те же dumb: `ChatListView` + `ChatThreadView` (не копии UI под desktop)

- [~] **Phone:** `/chats` → только list; `/chats/:id` → только thread (маршруты и switch в shell; экраны-заглушки)

- [ ] **Tablet:** `TwoPane(master: list, detail: thread | EmptyChatPlaceholder)`
- [ ] **Desktop:** list | thread | optional info pane (заглушка до фазы 5) через `ThreePane` при необходимости
- [x] Общие маршруты `/chats` и `/chats/:id` в `app_router.dart`
- [ ] На wide список **не** уезжает при выборе чата
- [ ] Deep link `/chats/:id` корректно открывает detail на всех ширинах
- [ ] Resize окна: сохранение выбранного `chatId`, без потери scroll state где возможно
- [ ] Не сливать list+thread в один Notifier/state «для desktop»

### 3.6. Shared UI (dumb)

- [ ] `TChatBubble`, `TMessageStatusIcon`, `TChatListTile` (префикс `T`, файлы `t_*.dart`)
- [ ] Empty state (нет чатов / не выбран чат на wide)
- [ ] Shimmer / loading skeletons
- [x] `TwoPane` (`shared/layouts/two_pane.dart`) + `MaxWidthBox`
- [ ] `ThreePane` (файл есть, пустой)

---

## Фаза 4 — Groups

**Цель:** вкладка **Groups** — список групп, создание, group chat; тот же паттерн, что у Chats: `GroupsShellScreen` + dumb list/thread из разных подпапок ([architecture_echat.md §4.3](./architecture_echat.md#43-masterdetail-chats--groups)).

### 4.1. Создание группы

- [ ] **Add Function _ Create Group** — Name Group, Members (dumb form)
- [ ] **Added Members / Select Members** — multi-select контактов
- [ ] `ChatRepository.createGroup` → `chats` type `group` + `members`
- [ ] System message: «X created the group»
- [ ] Wide: dialog / side sheet вместо full-screen flow

### 4.2. Список групп

- [ ] **Groups** — отдельная вкладка (фильтр `type == group`)
- [ ] `GroupListController` (можно reuse ChatList с фильтром) + dumb `GroupListView`

- [~] `GroupsShellScreen` — маршруты `/groups`, `/groups/:id`, `/groups/create`, `/groups/:id/info` и phone-stack switch есть; master–detail (`TwoPane`) и UI — нет

### 4.3. Group conversation

- [ ] **Groups _ Conversation** — лента с именем отправителя (reuse `ChatThreadView` props)
- [ ] **Chats _ Group Information** — название, аватар, members (detail pane на desktop)
- [ ] **Add members to group** — обновление `participantIds` + members
- [ ] Роли: owner / admin / member (базово)

### 4.4. Group settings (User/Group Information)

- [ ] Mute Notification toggle → `members.isMuted`
- [ ] Hide Chat / Hide Chat History → `members.isHidden`, `hideHistoryAt`
- [ ] Report / Block

---

## Фаза 5 — Profile & More

**Цель:** вкладки **Profile** и **More** по Figma; на desktop — контент в `MaxWidthBox`, rail остаётся.

### 5.1. Profile

- [ ] **Profile** — `ProfileScreen` + `ProfileView`: аватар, имя, email, eChatPublicId (copy)
- [ ] **Profile _ Edit** — изменение имени, аватара, about
- [ ] `UserRepository` + `UserController`
- [ ] **Logout** — `FirebaseAuth.signOut` + clear local state

### 5.2. More — настройки

- [ ] **More** — Language (en/ru), Dark Mode toggle, Sound
- [ ] `SettingsRepository` → `userSettings/{uid}`
- [ ] `ThemeMode` через `@riverpod` + persist в Firestore
- [ ] **Invite Friends** — share link / system share sheet (desktop: copy link fallback)
- [ ] **Security** — переход к PIN / biometrics settings
- [ ] **Help Center**, Terms, Privacy, About — static WebView или assets

### 5.3. User / Chat Information (1:1)

- [ ] **Chats _ User Information** — Media, Links & Documents, Mute, Protected Chat, Custom Color/BG
- [ ] На desktop — правая панель shell; на phone — отдельный route
- [ ] **User Information _ Media / Links / Documents** — query messages by type
- [ ] Video Call / Call buttons (→ фаза 6)

---

## Фаза 6 — Расширения

**Цель:** звонки, push, медиа, продвинутые настройки чата. Логика в Notifier/Data; UI — dumb views, встроенные в phone full-screen или desktop panes/dialogs.

### 6.1. Медиа в чате

- [ ] **Conversation _ Attachment** — picker photo/video/file (платформенный)
- [ ] Upload Storage → `chats/{chatId}/images|videos|files/`
- [ ] Message types: image, video, voice, file
- [ ] **Conversation _ Record** — голосовые (mobile-first; desktop — upload audio file)
- [ ] Превью медиа в ленте

### 6.2. Realtime

- [ ] Online / last seen в шапке чата (`/status`)
- [ ] Typing indicator (уже в 3.4 — polish)
- [ ] Read receipts (`readBy` map) + галочки UI

### 6.3. Звонки

- [ ] Entity `Call`, `CallRepository`
- [ ] **Chats _ Call / Calling / Video Calling** — smart overlay + dumb call UI
- [ ] Firestore `calls/{id}` — signaling metadata
- [ ] Интеграция WebRTC (Agora / LiveKit) — медиапоток; проверить desktop SDK
- [ ] Входящий звонок на MVP: in-app / local notification по Firestore `calls/{id}` (оба online); background FCM — фаза 9
- [ ] **Groups _ Call / Video Calling**

### 6.4. Уведомления (без Cloud Functions)

- [ ] In-app: подписка на новые сообщения / коллекцию `notifications` с клиента; respect `members.isMuted` и `userSettings`
- [ ] Local notifications (foreground / когда приложение живо) — опционально через платформенный плагин
- [ ] Запись FCM token → `users/{uid}/devices/{deviceId}` — можно сохранить заранее; **отправка** background push с сервера — не в MVP (фаза 9 + Blaze)
- [ ] Tap in-app / local notification → open chat (учитывать master–detail на wide)

### 6.5. Chat customization

- [ ] **Custom Color Chat** → `members.customColor`
- [ ] **Custom Background Chat** → upload + `members.customBackgroundUrl`
- [ ] **Protected Chat** — флаг `chats.isProtected` (UI; E2E — отдельный спринт)

### 6.6. Moderation

- [ ] **Report** → `reports/{id}`
- [ ] **Block** → `blocks/{id}` + hide chat
- [ ] Rules: blocked user cannot send messages

---

## Фаза 7 — Adaptive polish & multi-platform

**Цель:** выровнять UX на tablet/desktop и закрыть платформенные пробелы до релиза.

### 7.1. Desktop / tablet UX

- [ ] Keyboard shortcuts: поиск, новый чат, focus composer, Esc закрыть detail/modal
- [ ] Window resize / snap — стабильный breakpoint switch без мерцания
- [ ] Hover / context menu на chat tile (mute, pin, delete) — desktop
- [ ] Scrollbars и mouse wheel в списках и ленте
- [ ] Минимальные размеры окна (desktop)

### 7.2. Visual QA по breakpoints

- [ ] Пройти ключевые экраны: Auth, Chats shell, Thread, Groups, Profile, More
- [ ] Golden / screenshot: phone, tablet, desktop для shell + chats
- [ ] Empty / loading / error states во всех панелях master–detail

### 7.3. Платформенная готовность

- [ ] Windows / macOS / Linux: сборка debug + smoke auth/chats
- [ ] Web (если в scope): layout + Firebase web config
- [ ] File picker / share / notifications — абстракции в `shared/services`, не в dumb UI

---

## Фаза 8 — Релиз

**Цель:** стабильные сборки phone + tablet + desktop.

### 8.1. Качество

- [ ] Unit-тесты: repositories (Either), mappers DTO→Entity, маппинг sealed `Failure`
- [ ] Widget-тесты: dumb views без ProviderScope; smart — с overrides
- [ ] Тесты breakpoint: override `appBreakpointProvider` → phone vs desktop layout
- [ ] `flutter analyze` — 0 issues
- [ ] Обработка offline / retry (NetworkFailure)

### 8.2. UX polish

- [ ] Dark Mode — все экраны (89+89 из Figma) на всех ширинах
- [ ] Accessibility: semantics, contrast, keyboard traversal (desktop)
- [ ] Локализация `en` + `ru` (intl)
- [ ] Анимации переходов; на wide — без лишних full-screen transitions

### 8.3. Production Firebase

- [ ] SHA-1/SHA-256 release keystore в Console
- [ ] Firestore rules review (клиентские агрегаты: нет лишних полей, нет эскалации прав)
- [ ] Storage quotas, lifecycle rules
- [ ] Crashlytics / Analytics (опционально)

---

## Фаза 9 — Backlog

**Цель:** то, что сознательно отложено с MVP; COMING SOON из Figma.

### 9.1. Cloud Functions (опционально, нужен Blaze)

- [ ] Init `functions/` (TypeScript) + `firebase deploy --only functions`
- [ ] `onUserCreate` → `userSettings/{uid}` (вместо клиентского create)
- [ ] `onMessageCreate` → `lastMessage`, `unreadCount` (вместо клиентского batch); ужесточить rules снова
- [ ] FCM push при новом message / звонке (respect mute)
- [ ] Перенос агрегатов с клиента на сервер без ломки API репозиториев

### 9.2. Прочее

- [ ] COMING SOON из Figma (Stories и т.п. — по мере приоритизации)