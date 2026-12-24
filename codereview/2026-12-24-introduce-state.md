# Code review: `introduce_state.dart`

Дата: 2026-12-24  
Контекст: экспертное ревью текущего кода (не diff). Controller / view ещё пустые, screen — заглушка.  
Файл: `lib/src/features/onboarding/presentation/introduce/introduce_state.dart`  
Сверка: `introduce_state.freezed.dart`, `introduce_steps.dart`, `loading_state.dart`, `OnboardingRepository`, roadmap § Introduce, `codereview/learn/2026-12-22-onboarding-introduce-architecture.md` §7, `docs/dart-freezed.md` §5.

Analyzer (`dart analyze` по файлу): warning `unused_element` на `IntroduceState._`.  
Компиляция: `_IntroduceState` не реализует `isLastPage` и `readyToNavigate` — файл в текущем виде не собирается.

---

## Вердикт

**Request changes.** Набор полей совпадает с roadmap: `pageIndex`, `isCompleting`, `error`, `completed`, старт через `initial()`, getter’ы `isLastPage` / `readyToNavigate`. Контент шагов, layout и `PageController` в state не попали. Блокер: устаревший `introduce_state.freezed.dart` — после добавления `IntroduceState._()` и getter’ов codegen не перезапускали, проект не компилируется. До контроллера стоит поправить комментарий `error` (запись, не чтение) и формулу `readyToNavigate`.

---

## Что сделано хорошо

- Файл на месте: `presentation/introduce/introduce_state.dart`, имя по `file-naming`
- Freezed для UI state допустим и совпадает со стилем `LoadingState`
- Поля совпадают с roadmap: индекс, флаг записи, `Failure?`, `completed`
- `IntroduceState.initial()` задаёт `0 / false / false`; `error` по умолчанию `null`
- Ошибка — `Failure?`, без `String`
- `isLastPage` опирается на `IntroduceSteps.lastIndex`, без литерала `3`
- В state нет текстов слайдов, `IntroduceLayout`, breakpoint, `PageController`, `onboardingSeen`
- Импорты только presentation-справочник, `Failure` и Freezed; Riverpod / Flutter widgets нет
- Комментарии на русском

---

## Findings

### [critical] Устаревший `introduce_state.freezed.dart` — код не компилируется

- Где: `introduce_state.dart` (`const IntroduceState._()` + getter’ы) и `introduce_state.freezed.dart:232` (`class _IntroduceState implements IntroduceState`)
- Что: в исходнике есть private-конструктор и методы `isLastPage` / `readyToNavigate`. Сгенерированный класс по-прежнему `implements IntroduceState`, без `extends` и без `super._()`. Компиляция падает: `_IntroduceState` не реализует `isLastPage` и `readyToNavigate`. Analyzer даёт `unused_element` на `IntroduceState._`. У `LoadingState` после codegen класс `extends LoadingState` и вызывает `super._()`
- Почему: `docs/dart-freezed.md` §5 — `Class._()` нужен, чтобы сгенерированный класс **наследовал** модель и взял getter’ы. Пока `.freezed.dart` старый, любой импорт `IntroduceState` ломает сборку. Тот же класс ошибки уже был на `loading_state` (ревью 2026-12-12)
- Статус: open
- Направление: `dart run build_runner build --delete-conflicting-outputs`; в `.freezed.dart` должно стать `class _IntroduceState extends IntroduceState` и `: super._()`; повторно проверить компиляцию и analyzer

### [medium] Комментарий `error`: «чтение prefs» вместо ошибки записи

- Где: dartdoc класса (стр. 9) и поля `error` (стр. 21–22): «Ошибка чтения prefs»
- Что: Introduce prefs не читает. Чтение `onboardingSeen` делает Loading; при сбое repository возвращает `false`. Introduce вызывает `setOnboardingSeen()` → `Either<Failure, Unit>`; ошибку записи кладут в state
- Почему: по неверному комментарию controller может начать читать prefs на Introduce или ждать ошибку чтения, которой на этом экране нет. Контракт repository и разбор §7.1 фиксируют `error` как ошибку записи флага
- Статус: open
- Направление: в dartdoc класса и поля указать ошибку записи `onboardingSeen`; `null` — ошибки нет

### [medium] `readyToNavigate` расходится с `completed`

- Где: `introduce_state.dart:33–34` — `bool get readyToNavigate => completed && !isCompleting`
- Что: разбор архитектуры (§7.2) и сценарий успеха (§7.3): после записи `isCompleting: false`, `completed: true`; `readyToNavigate` совпадает с `completed`. Текущая формула требует ещё `!isCompleting`
- Почему: при успешном `complete()` controller обязан сбросить `isCompleting`. Если `completed: true` выставят, а `isCompleting` оставят `true`, getter останется `false`, smart не уйдёт на `/login`, повторный complete по roadmap игнорируется — экран застрянет. Два сигнала (`completed` и `readyToNavigate`) снова могут разъехаться, как `readyToNavigate` и `destination` у Loading
- Статус: open
- Направление: `bool get readyToNavigate => completed`; инвариант «успех ⇒ `isCompleting == false`» держать в controller. Либо явно задокументировать защитную формулу и покрыть её тестом

### [medium] Нет зеркального теста `IntroduceState`

- Где: `test/src/features/onboarding/presentation/introduce/` — файла `introduce_state_test.dart` нет
- Что: нет проверки `initial()`, `isLastPage` на `0` и `lastIndex`, `readyToNavigate` на старте / во время записи / после успеха / после ошибки
- Почему: getter’ы — контракт для controller и screen; без теста регрессия формулы и диапазона индекса не ловится. У соседних кусков Introduce тесты уже требовались в прошлых ревью
- Статус: open
- Направление: unit-тест без виджетов после починки codegen

### [low] У поля `completed` нет dartdoc

- Где: `introduce_state.dart:24` — `required bool completed`
- Что: у `pageIndex`, `isCompleting` и `error` комментарии есть, у `completed` нет
- Почему: без пояснения поле легко спутать с `isCompleting` или с `onboardingSeen`. Смысл: запись прошла успешно, smart может уходить на `/login`
- Статус: open

### [low] Инвариант `pageIndex` не зафиксирован; `isLastPage` через `==`

- Где: поле `pageIndex`, getter `isLastPage => pageIndex == IntroduceSteps.lastIndex`
- Что: допустимый диапазон `0…lastIndex` в state не описан. При `pageIndex > lastIndex` getter даёт `false`. `TIntroducePageIndicator` уже защищён `assert` на индекс
- Почему: источник правды — controller (`next` / `setPage`), но контракт снимка стоит явно указать; иначе view/`IntroduceSteps.at` получат `RangeError`
- Статус: open
- Направление: dartdoc `pageIndex`: `0…IntroduceSteps.lastIndex`; clamp в controller. Getter `==` достаточен, если индекс всегда в диапазоне

### [low] Комментарий `readyToNavigate` не называет маршрут

- Где: `introduce_state.dart:33` — «Можно идти дальше»
- Что: у `LoadingState` getter описан как сигнал smart уходить. Здесь не сказано, что выход один — `/login` после успешной записи
- Почему: «дальше» можно прочитать как следующий слайд
- Статус: open

### [info] Getter `canComplete` не обязателен

- Где: разбор архитектуры §7.2 предлагал `canComplete => !isCompleting && !completed`
- Что: в текущем файле getter’а нет; roadmap требует только `isLastPage` и `readyToNavigate`
- Почему: controller может проверить те же поля сам. Имеет смысл добавить, если view/controller начнут дублировать условие
- Статус: accepted

### [info] Roadmap ещё помечает `introduce_state.dart` как пустой

- Где: `docs/roadmap.md` статус на 2026-12-24 и чеклист Introduce
- Что: файл уже содержит модель, чеклист `[ ]`, в статусе «`introduce_view` / `controller` / `state` пустые»
- Почему: навигация по плану расходится с репозиторием; на код state не влияет
- Статус: open (документация)

---

## Рекомендуемый порядок правок

1. Перегенерировать Freezed и убедиться, что проект компилируется
2. Поправить dartdoc `error` / класса: ошибка записи `onboardingSeen`
3. Согласовать `readyToNavigate` с `completed` (или явно описать защитную формулу)
4. Добавить unit-тест state
5. Дописать комментарии `completed`, диапазон `pageIndex`, смысл `readyToNavigate`
6. Обновить статус в `docs/roadmap.md`
