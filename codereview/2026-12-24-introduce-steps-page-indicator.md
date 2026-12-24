# Code review: Introduce — `introduce_steps.dart` и `TIntroducePageIndicator`

Дата: 2026-12-24  
Контекст: экспертное ревью текущего кода (не diff).  
Файлы:
- `lib/src/features/onboarding/presentation/introduce/introduce_steps.dart`
- `lib/src/features/onboarding/presentation/introduce/widgets/t_introduce_page_indicator.dart`

Сверка: правила слоёв / file-naming / presentation, `docs/design_kimi/tokens.css` (`.onb .dots`), `docs/design_kimi/screens.js` (`ONB_STEPS`), тест `test/.../t_introduce_page_indicator_test.dart`, Widgetbook.

---

## Вердикт

**Approve with suggestions.** Оба файла на правильном месте: контент — presentation-справочник, индикатор — dumb `T*`. Тексты шагов совпадают с kimi, арт light/dark подключён, геометрия точек 8 / 26 / 7 совпадает с макетом. Перед встройкой в view стоит поправить тёмную тему и контракт индекса у индикатора и убрать двойной источник `count` у шагов.

---

## Что сделано хорошо

- `IntroduceStep` / `IntroduceSteps` живут в `presentation/`, без domain entity, DTO и Riverpod
- Слайды — `const`, индекс комментарием связан с `pageIndex` (`0…3`)
- `artLight` / `artDark` + `artFor({required bool isDark})` совпадают с наличием парных SVG
- `introduce5` в карусель не попал
- Заголовки и тексты один в один с `ONB_STEPS` в `docs/design_kimi/screens.js`
- `TIntroducePageIndicator`: dumb, props `count` + `index`, без Riverpod / breakpoint / `MediaQuery`-порогов
- Имя класса и файла по `file-naming` (`TIntroducePageIndicator`, `t_introduce_page_indicator.dart`)
- Размеры точки, активной «пилюли», зазора и радиуса взяты из kimi (`.onb .dots`)
- `AnimatedContainer` даёт смену ширины при листании
- Есть зеркальный widget-тест и use case в Widgetbook

---

## Findings

### [medium] Индикатор: неактивные точки не зависят от темы

- Где: `t_introduce_page_indicator.dart`, `build` — `TColors.neutral100` и `TColors.lightBlue500`
- Что: цвета зашиты. В light неактивная точка совпадает с `--outline` (`#D0D1DB`). В dark kimi задаёт `--outline: #4A4B62` (`TColors.neutral700` / `ColorScheme.dark.outline`)
- Почему: на тёмной волне `primary-container` точки останутся светло-серыми, виджет не следует теме
- Статус: fixed — неактивный цвет берётся из `Theme.of(context).colorScheme.outline` (`neutral100` в light, `neutral700` в dark)

### [medium] Индикатор: активная точка — сплошной цвет вместо градиента макета

- Где: `t_introduce_page_indicator.dart`, `decoration.color`
- Что: активная «пилюля» красится в `TColors.lightBlue500`. В kimi: `linear-gradient(135deg, #40C4FF, #03A9F4)` — это `TColors.gradientLightBlue`, тот же градиент, что у primary-кнопки
- Почему: расхождение с макетом и с соседними CTA онбординга
- Статус: fixed — у активной точки `BoxDecoration.gradient: TColors.gradientLightBlue`

### [medium] Индикатор: нет семантики текущей страницы

- Где: `t_introduce_page_indicator.dart`, корневой `Row`
- Что: дерево из декоративных контейнеров без `Semantics`
- Почему: скринридер не объявит «шаг 2 из 4»; проект уже закрывал такой пробел у `TBottomNavBar`
- Статус: accepted — `Semantics` добавлен и затем снят по просьбе; индикатор снова без отдельной озвучки

### [medium] Индикатор: нет проверки `count` / `index`

- Где: конструктор / `build` виджета
- Что: при `index` вне `0…count-1` ни одна точка не активна; при `count <= 0` получается пустой `Row`. Ошибки нет, assert нет
- Почему: у `TBottomNavBar` такой контракт уже защищён `assert`; баг во view проявится «молча»
- Статус: fixed — `assert` в конструкторе: `count > 0` и `index` в `0..count-1`

### [medium] Индикатор: тест покрывает только светлый happy-path

- Где: `test/src/features/onboarding/presentation/introduce/widgets/t_introduce_page_indicator_test.dart`
- Что: один кейс `count: 3, index: 1`, тема по умолчанию, без тёмной темы, крайних индексов и семантики
- Почему: регрессия цвета в dark и контракта индекса тестом не ловится
- Статус: fixed — `TAppTheme`, dark, крайние индексы и `assert`; проверка Semantics снята вместе с виджетом

### [medium] Шаги: `count` дублирует длину `all`

- Где: `introduce_steps.dart` — `static const int count = 4` и список `all` из четырёх элементов
- Что: два независимых литерала. Controller по плану опирается на `IntroduceSteps.count`
- Почему: при добавлении/удалении слайда легко разъедутся `count`, `lastIndex`, `all` и индикатор
- Статус: fixed — `count` и `lastIndex` считаются от `all.length` (повторное ревью: `codereview/2026-12-24-introduce-steps-page-indicator-rereview.md`)

### [medium] Шаги: нет зеркального теста справочника

- Где: `test/src/features/onboarding/presentation/introduce/` — файла `introduce_steps_test.dart` нет
- Что: roadmap явно требует проверку «4 шага, непустые поля, пути ассетов»
- Почему: опечатка в `TImages.*` или пустой `title`/`body` всплывёт только на экране
- Статус: open

### [low] Шаги: лишний приватный конструктор у `abstract final class`

- Где: `introduce_steps.dart` — `IntroduceSteps._();`
- Что: `abstract final class` уже нельзя создать; у `LoadingTimings` / `TSizes` конструктора нет
- Почему: шум и расхождение со стилем соседних констант
- Статус: fixed — приватный конструктор убран

### [low] Шаги: `at(index)` без проверки диапазона

- Где: `introduce_steps.dart` — `static IntroduceStep at(int index) => all[index];`
- Что: комментарий требует `0…lastIndex`, в debug нет `assert`
- Почему: `RangeError` из `List` менее явный, чем контракт метода
- Статус: open
- Направление: `assert(index >= 0 && index <= lastIndex)` перед доступом

### [low] Индикатор: магические числа размеров

- Где: `width: 7`, `8`, `26`, `radius: 4`, `duration: 250`
- Что: значения верные относительно kimi, но живут только внутри виджета
- Почему: при сверке с макетом и при повторном использовании их придётся искать по коду
- Статус: open
- Направление: именованные `static const` внутри виджета; в общие `TSizes` не обязательно, пока компонент локальный

### [low] Индикатор: анимация не учитывает «уменьшить движение»

- Где: `AnimatedContainer(duration: 250ms)`
- Что: длительность всегда 250 мс
- Почему: системный `MediaQuery.disableAnimations` не сокращает переход
- Статус: open

### [info] Тексты шагов — как в kimi; E2E в продукте ещё в backlog

- Где: `introduce_steps.dart`, шаг «Шифрование сообщений»
- Что: формулировка из макета: «шифруются на всём пути от отправителя до получателя». В roadmap E2E / Protected Chat — отдельный спринт
- Почему: для текущего UI копирайт совпадает с kimi; обещание E2E стоит сверить с фактической моделью шифрования до релиза
- Статус: accepted (тексты по макету)

### [info] Локализация

- Где: `title` / `body` в `IntroduceSteps`
- Что: строки зашиты по-русски, как и остальной UI без `l10n`
- Статус: accepted до появления локализации

---

## Рекомендуемый порядок правок

1. Тема и градиент точек, `assert` на `count`/`index`, `Semantics`
2. `count` из `all.length` (или тест на равенство) и тест справочника шагов
3. Дополнить тест индикатора тёмной темой и крайними индексами
4. Мелкий стиль: убрать лишний конструктор, `assert` в `at()`, именованные размеры
