# Повторное ревью: Introduce — `introduce_steps.dart` и `TIntroducePageIndicator`

Дата: 2026-12-24  
Контекст: повторное экспертное ревью текущего кода после правок.  
Предыдущее ревью: `codereview/2026-12-24-introduce-steps-page-indicator.md`  
Файлы:
- `lib/src/features/onboarding/presentation/introduce/introduce_steps.dart`
- `lib/src/features/onboarding/presentation/introduce/widgets/t_introduce_page_indicator.dart`
- `test/src/features/onboarding/presentation/introduce/widgets/t_introduce_page_indicator_test.dart`

Проверки: `dart analyze` по трём файлам — без замечаний; `flutter test` индикатора — 2 кейса, оба зелёные.

---

## Вердикт

**Approve with suggestions.** Закрыты тёмная тема точек, градиент активной «пилюли», двойной источник `count` и лишний конструктор `IntroduceSteps`. Слои, тексты kimi и геометрия индикатора в порядке. До встройки во view остаются a11y, `assert` контракта и тест справочника шагов.

---

## Что изменилось с прошлого ревью

| Пункт | Статус |
| --- | --- |
| Неактивные точки зависят от темы (`ColorScheme.outline`) | fixed |
| Активная точка — `TColors.gradientLightBlue` | fixed |
| Тест индикатора: `TAppTheme` + dark outline / градиент | частично: тёмная тема есть, крайние индексы и семантика нет |
| `count` / `lastIndex` считаются от `all.length` | fixed |
| Лишний `IntroduceSteps._()` | fixed |

---

## Что сделано хорошо

- `IntroduceSteps.count` и `lastIndex` — геттеры от `all.length`, второго литерала `4` больше нет
- Индикатор читает тему: light outline `neutral100`, dark `neutral700`
- Активная точка совпадает с градиентом primary-кнопки
- `IntroduceStep` остаётся presentation-моделью без Flutter/Riverpod в справочнике (`image_strings` только пути)
- Тексты по-прежнему совпадают с `ONB_STEPS`; восемь SVG `introduce_art_*` на месте
- Анализатор чистый, widget-тесты индикатора проходят

---

## Findings

### [medium] Индикатор: нет семантики текущей страницы

- Где: `t_introduce_page_indicator.dart`, корневой `Row`
- Что: декоративные контейнеры без `Semantics`
- Почему: скринридер не объявит «шаг 2 из 4»
- Статус: accepted — `Semantics` добавлен и затем снят по просьбе; индикатор снова без отдельной озвучки

### [medium] Индикатор: нет проверки `count` / `index`

- Где: конструктор / `build` виджета
- Что: при `index` вне `0…count-1` ни одна точка не активна; при `count <= 0` пустой `Row`
- Почему: у `TBottomNavBar` контракт индекса уже защищён `assert`
- Статус: fixed — `assert` в const-конструкторе: `count > 0` и `index` в `0..count-1`
- Направление: `assert(count > 0)` и `assert(index >= 0 && index < count)`

### [medium] Шаги: нет зеркального теста справочника

- Где: нет `test/src/features/onboarding/presentation/introduce/introduce_steps_test.dart`
- Что: roadmap требует проверку «4 шага, непустые поля, пути ассетов»
- Почему: опечатка в `TImages.*` или пустой текст всплывёт только на экране
- Статус: open

### [medium] Индикатор: тест без крайних индексов и семантики

- Где: `t_introduce_page_indicator_test.dart`
- Что: есть light/dark для `index: 1`; нет `index: 0`, последнего индекса и проверки Semantics
- Почему: регрессия первой/последней точки и a11y тестом не ловится
- Статус: fixed — кейсы `index: 0` / последний и тесты `assert`; проверка Semantics снята вместе с виджетом

### [low] Шаги: `count` и `lastIndex` больше не `const`

- Где: `introduce_steps.dart` — `static int get count => all.length`
- Что: раньше были `static const int`. Геттер убирает дубль, но значение нельзя использовать в const-контексте
- Почему: для `itemCount` / `IntroduceSteps.count` в controller геттер достаточен; `static const int count = all.length` после объявления `all` сохранил бы compile-time константу
- Статус: open (не блокер)

### [low] Шаги: `at(index)` без проверки диапазона

- Где: `introduce_steps.dart` — `static IntroduceStep at(int index) => all[index];`
- Что: комментарий требует `0…lastIndex`, в debug нет `assert`
- Статус: open

### [low] Индикатор: магические числа размеров

- Где: `7`, `8`, `26`, `radius: 4`, `duration: 250`
- Что: значения совпадают с kimi, имён констант нет
- Статус: open

### [low] Индикатор: анимация не учитывает «уменьшить движение»

- Где: `AnimatedContainer(duration: 250ms)`
- Статус: open

### [info] Тексты шагов — как в kimi; E2E в продукте ещё в backlog

- Статус: accepted (тексты по макету)

### [info] Локализация

- Статус: accepted до появления `l10n`

---

## Рекомендуемый порядок правок

1. `Semantics` и `assert` у индикатора
2. Тест `introduce_steps` (длина, непустые поля, существующие asset-пути)
3. Дополнить тест индикатора крайними индексами
4. По желанию: вернуть `const` у `count`, `assert` в `at()`, именованные размеры точек
