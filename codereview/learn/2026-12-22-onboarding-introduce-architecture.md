# Онбординг и Introduce: разбор архитектуры

Дата: 2026-12-22, дополнено 2026-12-23  
Контекст: обсуждение реализации `lib/src/features/onboarding` до написания кода. Loading уже готов; Introduce — заглушка.  
Файлы: `lib/src/features/onboarding/`, `docs/architecture_echat.md` §5.1, `docs/roadmap.md` §2.1

Переписка сохранена целиком: вопросы и ответы по организации фичи, контенту шагов, `IntroduceLayout`, полям `IntroduceState` и кнопкам, которые пишут `onboardingSeen`. 2026-12-23 добавлены: поток клика view → controller, порядок реализации, каркас `introduce_steps.dart` и схема `introduce_view.dart`.

---

## 1. Исходный запрос

Нужно реализовать `lib/src/features/onboarding`. Сначала без кода:

1. Как правильно организовать этот функционал.
2. Какие архитектурные компоненты понадобятся.
3. Какие есть варианты реализации и чем они отличаются.
4. Какие решения считаются хорошей практикой.

---

## 2. Как организовать функционал

Онбординг — два экрана вне `NavShell`, локальный флаг и без Firebase.

Поток из roadmap и архитектуры:

1. Холодный старт → `/loading`.
2. Loading читает `onboardingSeen` через `OnboardingRepository`.
3. `false` → `/introduce`; `true` → `/login`.
4. Introduce: Skip / «Начать» / завершение последнего шага → запись `onboardingSeen = true` → `/login`.
5. Auth guard (фаза 2.7) позже сам решит: сессия есть → `/chats` или setup профиля.

Контракт репозитория:

- `isOnboardingSeen()` — soft-fail в `false` (Loading снова покажет Introduce).
- `setOnboardingSeen()` — `Either<Failure, Unit>`; ошибку записи глотать нельзя, её обрабатывает Introduce.

Что уже есть:

| Часть | Статус |
| --- | --- |
| `domain/` + `data/` | готовы, покрыты тестами |
| `presentation/loading/` | готов |
| маршруты `/loading`, `/introduce` | есть |
| `presentation/introduce/` | заглушка: screen с текстом «Introduce», остальные файлы пустые |

Папки уже совпадают с `architecture_echat.md` §5.1: `loading/` и `introduce/` отдельно, без `phone/` / `tablet/` / `desktop/`. Domain, data и controller от ширины не зависят.

Introduce по макетам — один экран с четырьмя слайдами, а не четыре маршрута:

| Шаг | Тема |
| --- | --- |
| 1 | Групповые чаты |
| 2 | Видео- и голосовые звонки |
| 3 | Шифрование сообщений |
| 4 | Кроссплатформенность |

Ассеты `assets/images/introduce_1.svg` … `introduce_4.svg` уже в проекте. `introduce_5.svg` по `shared-widgets.md` относится к intro уведомлений, в эту карусель его не включать.

Две композиции, не три:

- **Phone** — full-bleed: арт, волна `primary-container`, «Начать», точки, «Пропустить» / «Далее».
- **Wide** (tablet = desktop) — колонка `MaxWidthBox` 440: арт, точки, «Пропустить» + pill «Далее».

Выбор раскладки делает только `IntroduceScreen` по `appBreakpointProvider`. `IntroduceView` получает `IntroduceLayout` (`phone` / `wide`) и breakpoint не читает.

---

## 3. Архитектурные компоненты

Поток тот же, что у Loading: smart → controller → repository → local datasource.

```
IntroduceScreen (smart)
  → IntroduceController
    → OnboardingRepository
      → OnboardingLocalDataSource
        → SharedPreferences
```

### Уже готово

- `OnboardingRepository` / `OnboardingRepositoryImpl`
- `OnboardingLocalDataSource` + `LocalStorage<bool>`
- `onboardingRepositoryProvider` (`keepAlive`)
- `MaxWidthBox`, `TSizes.maxOnboardingWidth` (440)
- `TButtonWidget` для CTA
- маршруты и `AppRoute.introduce` / `AppRoute.login`

### Нужно дописать в `presentation/introduce/`

| Файл | Роль |
| --- | --- |
| `introduce_screen.dart` | smart: `ref.watch` контроллера и breakpoint, выбор `phone`/`wide`, обёртка `MaxWidthBox` на wide, навигация на `/login` после успешной записи, показ ошибки записи |
| `introduce_view.dart` | dumb: `PageView`, арт, тексты, точки, кнопки; только props + callbacks |
| `introduce_controller.dart` | один Notifier на все ширины: текущий шаг, `next` / `skip` / `complete`, вызов `setOnboardingSeen` |
| `introduce_state.dart` | immutable UI-state: индекс шага, `isCompleting`, `Failure?`, флаг «можно уходить на login» |

### Имеет смысл добавить рядом

- **Контент шагов** — список из четырёх элементов (заголовок, текст, путь к SVG). Presentation-данные, не domain entity.
- **`IntroduceLayout`** — enum `phone` / `wide` в presentation.
- **Shared-виджеты по мере нужды:** `TOnboardingIllustration` (P2 в `shared-widgets.md`), индикатор точек, круглая кнопка «Далее» на phone. Если компонент живёт только на Introduce, его можно оставить локальным `T*` внутри фичи.
- **Тесты** — зеркало `test/src/features/onboarding/presentation/introduce/`: controller, view без `ProviderScope`, screen (phone/wide и переход на login).

### Что не понадобится

- Use case — логика не переиспользуется в двух фичах.
- Domain entity онбординга — нет предметной модели, только булев флаг в repository.
- Remote datasource / DTO — флаг локальный (`firebase-database.md` §12).
- Отдельный controller на wide.
- Firebase на этом экране.

Смежные, но не обязательные сейчас:

- `errorBannerProvider` из §10.5 — целевой способ показать ошибку записи. Если хост баннера ещё не готов, ошибку можно временно показать через тот же паттерн, что Loading (`TErrorView` / `Failure.displayMessage`).
- `GoRouter.redirect` по `onboardingSeen` — защита от deep link на `/introduce` после прохождения; отдельный шаг рядом с auth guard 2.7. Для MVP достаточно ветвления на Loading.

---

## 4. Варианты реализации

### A. Один маршрут `/introduce` + `PageView`

Рекомендуемый. Совпадает с макетом и с `architecture_echat.md` («IntroduceView: PageView»). Шаг — UI-state, свайп и кнопки меняют один индекс. Назад по системной кнопке уходит с онбординга целиком.

### B. Четыре маршрута `/introduce/1` … `/introduce/4`

Даёт deep link на конкретный шаг и историю «назад». Цена: четыре `GoRoute`, синхронизация URL и UI. Для экрана первого запуска избыточно.

### C. Где живёт текущий шаг

| Вариант | Плюсы | Минусы |
| --- | --- | --- |
| Индекс в `IntroduceController`, `PageController` только во view | Один источник правды; controller тестируется без виджетов; phone и wide делят state | View синхронизирует `PageView` с индексом из props |
| Индекс только в `PageController` / `setState` view | Меньше кода в Notifier | Шаг становится деталью вёрстки; Skip/Next/complete размазываются по view |
| `PageController` внутри Riverpod state | — | `PageController` — Flutter-объект с жизненным циклом; в state ему не место |

Правильная граница: controller хранит индекс и флаги завершения; view владеет `PageController` и анимацией страницы.

### D. `Notifier` или `AsyncNotifier`

- **`Notifier<IntroduceState>`** — экран не грузит данные при открытии. Контент шагов статичен. Запись флага — действие пользователя (`isCompleting` + `error`). Ближе к форме, чем к Loading.
- **`AsyncNotifier`** — как у Loading, где `build()` ждёт version и prefs. Для Introduce `AsyncValue.loading` на старте мешает: карусель можно показать сразу.

Для Introduce лучше обычный `Notifier`.

### E. Кто пишет `onboardingSeen` и кто навигирует

Архитектура: пишет controller, навигирует smart.

Варианты навигации:

1. Controller после успешной записи ставит в state `completed: true`; smart через `ref.listen` делает `context.goNamed(login)` — тот же приём, что у Loading с `destination`.
2. Smart вызывает `complete()`, ждёт результат и сам решает, куда идти. Either и повторный тап начинают жить в screen.

Первый вариант ближе к стилю Loading.

Когда писать флаг — см. раздел 8.

Пока запись не удалась, на `/login` не уходить: иначе при следующем запуске Loading снова покажет Introduce.

### F. Phone и wide: один view или два

- Один `IntroduceView` + prop `IntroduceLayout` — как в §5.1.
- Два view (`IntroducePhoneView` / `IntroduceWideView`) допустимы, если вёрстка сильно разъедется; оба остаются dumb и кормятся одним state.

Начинать лучше с одного view.

### G. Контент шагов: SVG из Figma или CSS-плейсхолдер kimi

В репозитории есть `introduce_1.svg` … `introduce_4.svg` — ближе к Figma. Макет kimi использует упрощённые бейджи. Для приложения брать SVG; kimi полезен как схема wide-композиции и русских текстов.

### H. Guard в роутере или только Loading

Сейчас единственный вход — Loading. Если вручную открыть `/introduce` после прохождения, карусель покажется снова. Позже `redirect` может отправлять с `/introduce` на `/login`, когда флаг уже `true`. Это защита маршрута, а не замена записи флага на Introduce.

---

## 5. Хорошая практика для этого проекта

- Presentation не знает `SharedPreferences`. Controller вызывает только `OnboardingRepository`. Ошибка записи — `Failure`, в UI — `displayMessage`.
- `IntroduceScreen` — `ConsumerWidget`: watch, breakpoint, callbacks, `goNamed`. `IntroduceView` — без Riverpod, без `AppBreakpoint`, без repository.
- Phone и wide делят `IntroduceController` и `IntroduceState`.
- Четыре слайда — константы presentation. Domain остаётся тонким: интерфейс репозитория.
- `PageController` не класть в Riverpod. В state — индекс, `isCompleting`, ошибка, признак завершения.
- Повторный Skip / «Начать» во время записи игнорируется (`isCompleting`). Флаг пишется один раз, значение всегда `true`.
- Сначала `setOnboardingSeen`, потом `/login`. Loading по-прежнему только читает флаг.
- Сбой записи — ошибка действия: пользователь остаётся на Introduce и может повторить. Это не `AsyncValue.error` всего экрана.
- Breakpoint только через `appBreakpointProvider`. Wide — `MaxWidthBox(440)`.
- Тесты: controller (next не выходит за 0…3, skip/complete вызывают repository, ошибка записи не ставит `completed`); view (phone/wide без Riverpod); screen (после `completed` уходит на login).

Порядок работ (data уже готов):

1. `IntroduceState` + контент четырёх шагов.
2. `IntroduceController`: шаги и `complete`.
3. `IntroduceView`: сначала одна композиция, затем вторая через `IntroduceLayout`.
4. `IntroduceScreen`: breakpoint, `MaxWidthBox`, навигация.
5. Тесты и сверка с Figma / kimi.

Продуктовые решения, которые стоит зафиксировать до кода:

1. «Начать» / Get started — на каждом шаге, как в Figma и kimi phone, или только в конце?
2. Wide — только «Пропустить» + «Далее», как в kimi, или тоже показывать «Начать»?
3. «Далее» на шаге 4 — завершает онбординг или кнопка на последнем шаге скрывается / меняется?

---

## 6. Контент шагов и `IntroduceLayout`

Запрос: раскрыть подробнее два пункта — список из четырёх элементов как presentation-данные и enum `IntroduceLayout`.

### 6.1. Что такое контент шагов

Introduce показывает четыре заранее известных слайда. Для каждого нужны:

- заголовок;
- поясняющий текст;
- путь к иллюстрации (`TImages.introduce1` … `introduce4`).

Это описание экрана, а не факт предметной области. Данные зашиты в макет, не приходят из Firestore, не зависят от пользователя и не меняются после записи `onboardingSeen`.

```
константа шагов  →  IntroduceView рисует слайд[pageIndex]
IntroduceController хранит только pageIndex (0…3)
```

Controller отвечает за «какой шаг сейчас» и «онбординг завершён». View по индексу берёт элемент из списка и рисует заголовок, текст и SVG.

### 6.2. Почему это presentation, а не domain entity

Domain entity — модель предметной области: `Message`, `UserProfile`, позже `Chat`. У неё есть идентичность, она приходит через repository, её читают несколько слоёв.

| Свойство | Слайд Introduce | Domain entity |
| --- | --- | --- |
| Откуда данные | константы приложения / макет | repository → datasource |
| Кто потребляет | только UI Introduce | notifier, иногда несколько экранов |
| Срок жизни | пока открыт экран (справочник) | сессия / документ в БД |
| Меняется ли | только вместе с дизайном | действия пользователя, сервер |
| Нужен ли `Either` / маппинг DTO | нет | да, на границе data |

Правило слоёв: UI state и presentation-модели живут в `presentation/`. Папка `domain/entities/` у onboarding пустая — так и должно остаться. Единственный доменный контракт фичи — `OnboardingRepository` с флагом `onboardingSeen`.

`IntroduceStep` в domain заставил бы domain знать пути к SVG и русские строки макета. DTO не нужен: нет JSON и Firestore-документа.

### 6.3. Почему контент не кладут в `IntroduceState`

`IntroduceState` хранит изменяемое состояние экрана: индекс, запись флага, ошибка, можно ли уходить на `/login`.

Список из четырёх слайдов за жизнь экрана не меняется. Если копировать его в state, controller будет таскать неизменяемый справочник через каждый `copyWith`.

Разделение:

- **state** — «мы на шаге 2, запись ещё не идёт»;
- **контент** — «шаг 2 = такой заголовок, такой текст, такой SVG».

### 6.4. Форма одного элемента

Маленькая immutable-модель presentation, условно `IntroduceStep`:

- `title`
- `body`
- `imageAsset` (лучше из `TImages`)

Стабильный идентификатор шага (`groupChats`, `calls`, …) полезен, если появятся разные иллюстрации light/dark или аналитика. Для первой версии хватает трёх полей.

Список — `const`, длина всегда 4. Controller проверяет индекс относительно этой длины.

Тексты сейчас можно держать по-русски: в проекте ещё нет `l10n`. Когда появится локализация, модель начнёт опираться на ключи или `AppLocalizations`; пути к SVG останутся presentation-константами.

### 6.5. Где физически хранить

1. Прямо в `introduce_view.dart` — нормально, пока файл короткий. Минус: вёрстка смешивается со справочником слайдов.
2. Отдельный файл в `presentation/introduce/` (`introduce_steps.dart` или `introduce_content.dart`) — лучший вариант для текущего объёма. Как `loading_timings.dart` рядом с Loading.
3. Enhanced enum шагов — удобно связать индекс и смысл типом. Для `PageView` всё равно нужен порядок `values`; числовой индекс в state проще стыкуется с `PageController`.

Не класть список:

- в `domain/`;
- в `utils/constants/` рядом с цветами — это контент одной фичи;
- в `IntroduceController` как поле state;
- в assets JSON.

Контент шагов ссылается на `TImages.introduce1`…`introduce4`. `introduce5` к этой карусели не относится.

### 6.6. Кто что знает про шаги

| Компонент | Знает контент шагов? | Знает индекс? |
| --- | --- | --- |
| `IntroduceController` | нет, только `steps.length` или константу числа шагов | да |
| `IntroduceState` | нет | да, `pageIndex` |
| `IntroduceView` | да, читает список и рисует `steps[pageIndex]` | да, из props |
| `IntroduceScreen` | нет | прокидывает state во view |
| Domain / data | нет | нет |

Число шагов controller должен знать, иначе `next` не поймёт, что шаг последний. Достаточно одной константы `IntroduceSteps.count` или длины того же списка. Дублировать «4» в controller и во view не стоит.

Проверки:

- тест константы: ровно 4 шага, непустые title/body и существующий asset-путь;
- тест controller: `pageIndex` не выходит за `0…3`, контент не нужен;
- тест view: при `pageIndex: 1` на экране заголовок второго шага.

### 6.7. Зачем `IntroduceLayout`

`AppBreakpoint` (`phone` / `tablet` / `desktop`) — порог ширины окна, его читает smart через `appBreakpointProvider`.

У Introduce композиций две, не три: tablet и desktop совпадают. Если передать во view `AppBreakpoint`, dumb начнёт знать три значения и сам решать, что tablet и desktop рисуются одинаково. Dumb breakpoint не читает и пороги `MediaQuery` не использует.

`IntroduceLayout` — узкий контракт экрана:

- `phone` — full-bleed: арт, волна, «Начать», точки, «Пропустить» / круглая «Далее»;
- `wide` — колонка: арт крупнее, точки, «Пропустить» + pill «Далее».

### 6.8. Кто переводит breakpoint в layout

Только `IntroduceScreen`:

1. `ref.watch(appBreakpointProvider)`;
2. `phone` → `IntroduceLayout.phone`;
3. `tablet` или `desktop` → `IntroduceLayout.wide`;
4. на wide оборачивает view в `MaxWidthBox(maxWidth: TSizes.maxOnboardingWidth)` (440);
5. передаёт `layout` во `IntroduceView`.

Так зафиксировано в `architecture_echat.md` §5.1. Controller в этой цепочке не участвует.

`MaxWidthBox` остаётся снаружи view, в smart.

### 6.9. Почему не обойтись числами, как у Loading

У Loading композиция одна, меняются размеры логотипа. `LoadingScreen` передаёт `widthLogo`, `widthLogoEchat`, `widthSlogan`.

У Introduce меняется схема экрана: волна и «Начать» на phone; «Далее» на phone круглая, на wide — pill. Enum честнее набора флагов `showWave`, `usePillNext`, `artScale`.

Мелкие размеры внутри `phone` можно добавить отдельными props. Layout отвечает за выбор композиции.

### 6.10. Где объявить enum

Рядом с экраном, в presentation Introduce:

- `introduce_view.dart` — если enum нужен только view и screen;
- `introduce_state.dart` — рядом с другими типами экрана, по аналогии с `LoadingPhase`;
- отдельный маленький файл — если enum начнут импортировать несколько виджетов фичи.

В `utils/constants/breakpoints.dart` не класть: `AppBreakpoint` общий, `IntroduceLayout` — словарь одного экрана.

В `IntroduceState` layout не нужен. Ширина окна меняется при повороте независимо от шага карусели. Layout каждый раз заново вычисляет smart.

### 6.11. Что view делает с `layout`

Внутри `IntroduceView` — `switch` по `IntroduceLayout`:

- `phone` собирает full-bleed scaffold с волной;
- `wide` собирает центрированную колонку без волны.

Общие куски (арт, заголовок, текст, точки, колбэки) можно вынести в локальные dumb-виджеты. Различается каркас, не данные шага.

View не импортирует `app_breakpoint_provider.dart`, не вызывает `MediaQuery` для порогов 600 / 1024, не решает, нужен ли `MaxWidthBox`.

При повороте, если ширина стала ≥ 600, smart передаст `wide`. Индекс шага сохранится в controller.

### 6.12. Связь двух пунктов

- **контент** — что показать на шаге N;
- **layout** — в какой композиции это показать.

View комбинирует оба props. Controller не знает ни тексты слайдов, ни `IntroduceLayout`.

---

## 7. Что должен включать `introduce_state.dart`

Запрос: какая ответственность у файла состояния Introduce.

Файл описывает снимок UI экрана: то, что меняется от действий пользователя и от записи флага. Переходы (`next`, `skip`, `complete`) — в `introduce_controller.dart`. Архитектура: `IntroduceController` хранит шаг и завершение онбординга.

### 7.1. Обязательные поля

| Поле | Тип | Зачем |
| --- | --- | --- |
| `pageIndex` | `int` | Текущий слайд, `0…3`. View выбирает контент шага и активную точку. |
| `isCompleting` | `bool` | Идёт запись `onboardingSeen`. Кнопки завершения на это время не принимают повторный тап. |
| `error` | `Failure?` | Ошибка записи флага. `null` — ошибки нет. В UI уходит только `displayMessage`. |
| `completed` | `bool` | Запись прошла успешно, smart может уходить на `/login`. |

Стартовый снимок: `pageIndex: 0`, `isCompleting: false`, `error: null`, `completed: false`.

Introduce — синхронный экран: слайды известны заранее, prefs при открытии читать не нужно (это уже сделал Loading). State — обычный класс для `Notifier`, без `AsyncValue` вокруг всего экрана.

### 7.2. Вычисляемые свойства

Считать из полей, не хранить отдельно:

- `isFirstPage` → `pageIndex == 0`
- `isLastPage` → `pageIndex == lastIndex`
- `canComplete` → сейчас не идёт запись и онбординг ещё не завершён
- `readyToNavigate` → то же, что `completed`; имя можно взять как у `LoadingState`

`isLastPage` нужен view и controller: на последнем шаге «Далее» либо завершает онбординг, либо меняет вид кнопки.

### 7.3. Поведение полей по сценариям

**«Далее» на шагах 1–3.** Меняется только `pageIndex`.

**Свайп `PageView`.** Тот же `pageIndex`. Источник правды — state, анимация страницы догоняет индекс.

**Skip / «Начать» / завершение.** Сначала `isCompleting: true`, `error: null`. При успехе — `isCompleting: false`, `completed: true`. Smart по `completed` делает `goNamed(login)`.

**Ошибка записи.** `isCompleting: false`, `error: failure`, `completed` остаётся `false`. Пользователь остаётся на том же слайде.

Пока `isCompleting == true` или `completed == true`, повторный complete игнорируется.

### 7.4. Что в этот файл не класть

- Контент шагов — заголовки, тексты, пути SVG.
- `IntroduceLayout` и breakpoint.
- `PageController`.
- `onboardingSeen` — на Introduce пользователь уже попал, потому что флаг был `false`.
- Тексты кнопок, цвета, scale арта 0.85 / 1.
- `AppRoute.login` как destination. У Loading маршрутов два, поэтому там `destination`. У Introduce выход один — `/login`. Флага `completed` достаточно. `AppRoute` можно положить ради единообразия с Loading, но для этого экрана это лишнее поле.
- Строка ошибки. В state только `Failure?`.

### 7.5. Freezed или обычный класс

Для UI state Freezed не обязателен. У Loading он уже использован, в `architecture_echat.md` §7.4 пример `LoginState` тоже на Freezed. Для Introduce логично так же: immutable-поля, `copyWith`, равенство для тестов.

`IntroduceLayout` лучше держать у view/screen. `IntroduceStep` — у контента шагов. В `introduce_state.dart` достаточно `IntroduceState` и getter’ов.

Комментарии и dartdoc — на русском, как в `loading_state.dart`.

### 7.6. Стыковка с остальными файлами

```
IntroduceController  →  пишет IntroduceState
IntroduceScreen      →  watch state, передаёт pageIndex / isCompleting / error во view
IntroduceView        →  рисует слайд steps[pageIndex], дизейблит кнопки при isCompleting
```

Итого: класс `IntroduceState` с `pageIndex`, `isCompleting`, `error`, `completed`, фабрика начального снимка и getter’ы вроде `isLastPage` / `readyToNavigate`.

---

## 8. Какая кнопка записывает `onboardingSeen`

Запрос: какая кнопка пишет флаг.

Флаг пишет завершение онбординга, а не любая кнопка на экране. Сейчас это ещё не подключено: `setOnboardingSeen` готов, Introduce его не вызывает. Loading флаг только читает.

По комментарию в `onboarding_local_datasource.dart` запись делается после завершения Introduce: **Skip / Get started**. В русской вёрстке это **«Пропустить»** и **«Начать»**.

| Кнопка | Phone | Wide (макет kimi) | Пишет `onboardingSeen`? |
| --- | --- | --- | --- |
| **«Пропустить» / Skip** | да | да | да, сразу завершает онбординг |
| **«Начать» / Get started** | да, на всех 4 шагах Figma | в kimi на wide нет | да, сразу завершает онбординг |
| **«Далее» / Next** на шагах 1–3 | да | да | нет, только следующий слайд |
| **«Далее» / Next** на шаге 4 | в Figma кнопка есть | в kimi pill «Далее» | в документах явно не сказано |

Roadmap формулирует шире: «Skip / Next / Get started → записать флаг → `/login`». Это список кнопок экрана, а не правило «каждое нажатие Next пишет prefs». Иначе «Далее» на первом слайде сразу уводило бы на Login.

Практичное правило для реализации:

1. **«Пропустить»** и **«Начать»** вызывают один и тот же `complete()` → `setOnboardingSeen()` → при успехе `/login`.
2. **«Далее»** на шагах 1–3 только увеличивает `pageIndex`.
3. **«Далее»** на шаге 4 лучше тоже считать завершением: иначе с последнего слайда некуда идти, особенно на wide, где «Начать» в макете kimi нет.

Пишет не view и не кнопка напрямую, а `IntroduceController.complete()` через `OnboardingRepository.setOnboardingSeen()`. Smart после успешной записи уводит на `/login`.

Расхождение формулировок:

- `docs/roadmap.md` §2.1: Skip / Next / Get started → запись флага → `/login`.
- `onboarding_local_datasource.dart`: запись после завершения Introduce (Skip / Get started).
- `docs/architecture_echat.md` §5.1: переход `/introduce` → `/login` после записи `onboardingSeen` делает smart; конкретные кнопки не перечислены.

---

## 9. Сохранение переписки

Сначала была просьба сохранить всю переписку в `codereview/learn`. В Ask mode запись была недоступна. После переключения в Agent mode переписка сохранена в этот файл.

---

## 10. Как контроллер узнаёт о переходе на новый шаг

Запрос 2026-12-23: на `introduce_view.dart` клик по кнопке перехода на новый шаг. Как `introduce_controller.dart` узнает, что произошёл переход и индекс изменился?

На момент ответа `introduce_view.dart`, `introduce_controller.dart` и `introduce_state.dart` ещё пустые; `IntroduceScreen` показывает заглушку «Introduce».

Контроллер сам клик не видит. `IntroduceView` — dumb: без Riverpod и без ссылки на controller. Индекс меняет контроллер, экран заново отдаёт новый индекс во view.

```
Клик «Далее» в IntroduceView
        │
        ▼
  onNext()          ← колбэк, который view получил снаружи
        │
        ▼
IntroduceScreen     ← smart, единственный, кто знает Riverpod
  ref.read(introduceControllerProvider.notifier).next()
        │
        ▼
IntroduceController.next()
  state = state.copyWith(pageIndex: pageIndex + 1)
        │
        ▼
IntroduceScreen снова watch state
        │
        ▼
IntroduceView(pageIndex: state.pageIndex, onNext: …)
  рисует слайд steps[pageIndex] и активную точку
```

Контроллер узнаёт о переходе в тот момент, когда smart вызывает его метод `next()`. Отдельной подписки view → controller нет.

Роли:

- **`introduce_view.dart`** принимает `pageIndex` и колбэки `onNext`, `onSkip`, `onGetStarted`, при свайпе `onPageChanged`. По нажатию вызывает `onNext`. Индекс внутри view не хранится как источник правды.
- **`introduce_screen.dart`** делает `watch` контроллера и передаёт во view данные и действия.
- **`introduce_controller.dart`** в `next()` читает `state.pageIndex`, проверяет границы и `isCompleting`, записывает новый state. Riverpod уведомляет `IntroduceScreen`.

View не должен вызывать контроллер напрямую: иначе появится Riverpod в dumb, тест без `ProviderScope` сломается.

Свайп `PageView`: `onPageChanged(index)` → screen → `controller.setPage(index)` → новый `pageIndex`. Кнопка «Далее» и свайп сходятся в одном поле.

Контроллер не ищет кнопку в дереве, не слушает `PageController` и не читает индекс из view. Источник правды после клика — `IntroduceState.pageIndex`.

---

## 11. Порядок реализации Introduce

Запрос: написать порядок, что реализовывать.

Domain, data, Loading и маршруты уже готовы. Дальше закрывается только Introduce: от состояния к экрану, затем тесты.

Перед кодом зафиксировать три решения: «Начать» на каждом шаге или только в конце; на wide показывать ли «Начать»; «Далее» на шаге 4 завершает онбординг или нет. Порядок ниже исходит из правила: «Пропустить» и «Начать» завершают, «Далее» на шагах 1–3 листает, на шаге 4 тоже завершает.

### 11.1. Контент шагов

Файл рядом с экраном, например `introduce_steps.dart`.

- модель одного слайда: заголовок, текст, путь SVG;
- константный список из 4 шагов и `count`;
- `introduce5` в карусель не включать.

### 11.2. `introduce_state.dart`

Снимок: `pageIndex`, `isCompleting`, `error` (`Failure?`), `completed`, начальный снимок и getter’ы `isLastPage` / `readyToNavigate`. Не класть тексты слайдов, `IntroduceLayout`, `PageController`, breakpoint. Если Freezed — сразу `build_runner`.

### 11.3. `introduce_controller.dart`

Один `Notifier` на все ширины: `build()`, `next()`, `setPage(index)`, `complete()`. Повторный `complete()` во время записи игнорировать. UI на этом шаге не нужен: контроллер проверяется unit-тестами с фейковым `OnboardingRepository`.

### 11.4. Каркас `introduce_view.dart`

Сначала одна композиция, лучше phone. Props: `pageIndex`, `isCompleting`, layout, колбэки. `PageView` и `PageController` живут во view. «Далее» только вызывает `onNext`. Без Riverpod, без `AppBreakpoint`, без repository.

### 11.5. `introduce_screen.dart`

Smart склеивает view и controller: `watch` state и breakpoint; колбэки → методы controller; при `completed` — `goNamed(login)`; ошибка записи — `Failure.displayMessage`.

### 11.6. `IntroduceLayout` и wide

Enum `phone` / `wide`. В screen: phone против tablet/desktop. Wide обернуть в `MaxWidthBox(440)`. Поворот не должен сбрасывать `pageIndex`.

### 11.7. Вёрстка по макету

SVG шагов, волна phone, точки, `TButtonWidget`, круглая «Далее» на phone, scale арта 0.85 / 1, disable кнопок при `isCompleting`. Уже есть локальный виджет `widgets/t_introduce_page_indicator.dart` (`TIntroducePageIndicator`).

### 11.8. Тесты

Зеркало `test/src/features/onboarding/presentation/introduce/`: controller, view без `ProviderScope`, screen (phone/wide и уход на login).

### 11.9. Сквозная проверка

1. Первый запуск: Loading → Introduce → шаги / Skip → Login.
2. Повторный запуск: Loading → сразу Login.
3. Ошибка записи: остаётесь на Introduce.

Loading, repository и datasource не переписываются: Introduce только вызывает готовый `setOnboardingSeen()`.

---

## 12. Структура `introduce_steps.dart`

Запрос: показать структуру страницы `introduce_steps.dart`.

Файла на момент ответа не было. Каркас кладётся в `lib/src/features/onboarding/presentation/introduce/`. Это справочник слайдов: без виджетов, без Riverpod, без state.

К 2026-12-23 в `TImages` два набора ассетов: Figma (`introduce1`…`introduce4`) и арт kimi с темами (`introduceArt1Light` / `Dark` …). В шаге удобнее хранить пару light/dark — view выбирает путь по теме.

```dart
import 'package:flutter_echat/src/utils/constants/image_strings.dart';

/// Один слайд карусели Introduce.
///
/// Presentation-данные макета: не entity и не часть IntroduceState.
class IntroduceStep {
  const IntroduceStep({
    required this.title,
    required this.body,
    required this.artLight,
    required this.artDark,
  });

  /// Заголовок слайда.
  final String title;

  /// Поясняющий текст.
  final String body;

  /// SVG для светлой темы.
  final String artLight;

  /// SVG для тёмной темы.
  final String artDark;

  /// Путь к арту по текущей теме.
  String artFor({required bool isDark}) => isDark ? artDark : artLight;
}

/// Константы четырёх шагов Introduce.
///
/// Индекс в [all] совпадает с `IntroduceState.pageIndex` (`0…3`).
abstract final class IntroduceSteps {
  IntroduceSteps._();

  /// Число слайдов. Controller опирается на него в `next` / `isLastPage`.
  static const int count = 4;

  /// Индекс последнего слайда.
  static const int lastIndex = count - 1;

  /// Слайды в порядке показа.
  static const List<IntroduceStep> all = [
    IntroduceStep(
      title: 'Групповые чаты',
      body:
          'Общайтесь сразу с несколькими участниками в групповом чате — делитесь моментами, файлами и звонками в одном месте.',
      artLight: TImages.introduceArt1Light,
      artDark: TImages.introduceArt1Dark,
    ),
    IntroduceStep(
      title: 'Видео- и голосовые звонки',
      body:
          'Мгновенно переходите от переписки к видео- и голосовым звонкам — без сторонних сервисов.',
      artLight: TImages.introduceArt2Light,
      artDark: TImages.introduceArt2Dark,
    ),
    IntroduceStep(
      title: 'Шифрование сообщений',
      body:
          'Ваша переписка защищена: сообщения шифруются на всём пути от отправителя до получателя.',
      artLight: TImages.introduceArt3Light,
      artDark: TImages.introduceArt3Dark,
    ),
    IntroduceStep(
      title: 'На любой платформе',
      body:
          'Ваши чаты всегда под рукой — на телефоне, планшете и компьютере.',
      artLight: TImages.introduceArt4Light,
      artDark: TImages.introduceArt4Dark,
    ),
  ];

  /// Слайд по индексу. Индекс должен быть в `0…lastIndex`.
  static IntroduceStep at(int index) => all[index];
}
```

Кто чем пользуется:

| Кто | Что берёт |
| --- | --- |
| `IntroduceController` | только `IntroduceSteps.count` / `lastIndex` |
| `IntroduceView` | `IntroduceSteps.at(pageIndex)` → заголовок, текст, `artFor(isDark: …)` |
| `TIntroducePageIndicator` | `count: IntroduceSteps.count`, `index: pageIndex` |
| `IntroduceState` | контент не хранит, только `pageIndex` |

`introduce5` сюда не входит. Если рисовать Figma-иллюстрации вместо арта kimi, достаточно одного поля `imageAsset` с `TImages.introduce1`…`introduce4`.

---

## 13. Схема `introduce_view.dart`

Запрос: показать структуру `introduce_view.dart` в виде схемы.

Файл на момент ответа пустой. `MaxWidthBox` остаётся в `IntroduceScreen`, во view его нет.

### 13.1. Место view на экране

```mermaid
flowchart TB
  Screen["IntroduceScreen smart"]
  View["IntroduceView dumb"]
  Indicator["TIntroducePageIndicator"]
  Button["TButtonWidget"]
  Steps["IntroduceSteps"]

  Screen -->|"layout, pageIndex, isCompleting"| View
  Screen -->|"onNext, onSkip, onGetStarted, onPageChanged"| View
  View -->|"index, count"| Indicator
  View -->|"Начать / Далее pill"| Button
  View -->|"steps.at pageIndex"| Steps
  View -->|"клик / свайп"| Screen
```

### 13.2. Контракт файла

```mermaid
classDiagram
  class IntroduceView {
    +IntroduceLayout layout
    +int pageIndex
    +bool isCompleting
    +VoidCallback onNext
    +VoidCallback onSkip
    +VoidCallback onGetStarted
    +ValueChanged~int~ onPageChanged
  }

  class IntroduceLayout {
    phone
    wide
  }

  IntroduceView --> IntroduceLayout
```

`IntroduceView` лучше сделать `StatefulWidget`: внутри живёт `PageController`. Riverpod, `AppBreakpoint` и repository во view не входят.

### 13.3. Дерево виджетов

```mermaid
flowchart TB
  Root["IntroduceView"]
  Switch{"layout"}
  Phone["Phone: full-bleed"]
  Wide["Wide: колонка без MaxWidthBox"]

  Root --> Switch
  Switch -->|phone| Phone
  Switch -->|wide| Wide

  Phone --> PSafe["SafeArea"]
  PSafe --> PCol["Column"]
  PCol --> PPager["PageView слайдов"]
  PPager --> PSlide["арт scale 0.85 + title + body"]
  PCol --> PWave["волна primary-container"]
  PWave --> PStart["TButtonWidget Начать"]
  PWave --> PDots["TIntroducePageIndicator"]
  PWave --> PRow["Row"]
  PRow --> PSkip["Пропустить → onSkip"]
  PRow --> PNext["круглая Далее → onNext"]

  Wide --> WCol["Column по центру"]
  WCol --> WPager["PageView слайдов"]
  WPager --> WSlide["арт scale 1 + title + body"]
  WCol --> WDots["TIntroducePageIndicator"]
  WCol --> WRow["Row"]
  WRow --> WSkip["Пропустить → onSkip"]
  WRow --> WNext["TButtonWidget Далее → onNext"]
```

Общий кусок для обеих веток — слайд `PageView`: арт текущего шага, заголовок, текст. Его можно вынести в локальный dumb внутри того же файла или в `widgets/`.

### 13.4. Что рисует один слайд

```mermaid
flowchart LR
  Index["pageIndex"] --> Step["IntroduceSteps.at"]
  Step --> Art["SVG artFor isDark"]
  Step --> Title["title"]
  Step --> Body["body"]
  Index --> Dots["TIntroducePageIndicator"]
```

### 13.5. Поток кнопки «Далее»

```mermaid
sequenceDiagram
  participant User
  participant View as IntroduceView
  participant Screen as IntroduceScreen
  participant Ctrl as IntroduceController

  User->>View: тап Далее
  View->>Screen: onNext()
  Screen->>Ctrl: next()
  Ctrl->>Ctrl: pageIndex + 1
  Ctrl-->>Screen: новый state
  Screen->>View: pageIndex новый
  View->>View: PageController.animateToPage
```

View индекс сам не увеличивает. Он вызывает колбэк и после rebuild догоняет `PageController` до `pageIndex` из props.

### 13.6. Что во view не класть

- `ref`, `IntroduceController`, `OnboardingRepository`
- `appBreakpointProvider` и пороги 600 / 1024
- `MaxWidthBox` — обёртка smart на wide
- запись `onboardingSeen` и `goNamed(login)`
- хранение `pageIndex` как источника правды

---

## 14. Состояние файлов на 2026-12-23

На момент дополнения:

- `introduce_screen.dart` — заглушка «Introduce»
- `introduce_view.dart`, `introduce_controller.dart`, `introduce_state.dart` — пустые
- `introduce_steps.dart` — ещё не создан
- `widgets/t_introduce_page_indicator.dart` — есть (`TIntroducePageIndicator`)
- в `TImages` добавлены `introduceArt1`…`4` light/dark
- в `assets/images/` лежат и Figma SVG, и арт kimi

---

## 15. Обновление файла

2026-12-23 по просьбе обновить этот файл в него дописаны разделы 10–14: поток клика, порядок реализации, каркас шагов, схема view и фактическое состояние файлов.
