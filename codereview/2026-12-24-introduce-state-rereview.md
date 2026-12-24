# Code review (повторно): `introduce_state.dart`

Дата: 2026-12-24  
Контекст: повторное экспертное ревью после правок. Предыдущий лог — `codereview/2026-12-24-introduce-state.md`.  
Файл: `lib/src/features/onboarding/presentation/introduce/introduce_state.dart`  
Сверка: `introduce_state.freezed.dart`, `introduce_steps.dart`, `OnboardingRepository`, roadmap § Introduce.

Проверки: `dart analyze` по файлу — без замечаний. Компиляция getter’ов проходит: `_IntroduceState extends IntroduceState` и вызывает `super._()`. `dart format --set-exit-if-changed` — файл не отформатирован.

---

## Вердикт

**Approve with suggestions.** Блокер сборки закрыт: Freezed перегенерирован, `isLastPage` / `readyToNavigate` доступны, analyzer чистый. У поля `error` комментарий теперь про запись. До контроллера остаются: dartdoc класса всё ещё говорит «ошибка чтения prefs», формула `readyToNavigate`, тест state и мелкий формат комментария `error`.

---

## Статус прошлого ревью

| Finding | Было | Сейчас |
| --- | --- | --- |
| Устаревший `.freezed.dart`, код не компилируется | critical / open | **fixed** — `extends IntroduceState`, `: super._()`; compile + analyze ок |
| Комментарий `error`: «чтение prefs» | medium / open | **частично**: поле исправлено; dartdoc класса (стр. 9) всё ещё «ошибка чтения prefs» |
| `readyToNavigate` расходится с `completed` | medium / open | open |
| Нет теста `IntroduceState` | medium / open | open |
| У `completed` нет dartdoc | low / open | **fixed** — «Завершено onboarding?» |
| Инвариант `pageIndex` не зафиксирован | low / open | open |
| Комментарий `readyToNavigate` не называет маршрут | low / open | open |
| `canComplete` не обязателен | info / accepted | без изменений |
| Roadmap помечает state как пустой | info / open | open |

---

## Что сделано хорошо

- Codegen актуален: getter’ы компилируются, `IntroduceState._` больше не `unused_element`
- Поле `error`: запись `onboardingSeen`, `null` — ошибки нет, в UI — `Failure.displayMessage`
- У `completed` появился dartdoc
- Набор полей по-прежнему совпадает с roadmap; лишнего в state нет
- `initial()` и опора `isLastPage` на `IntroduceSteps.lastIndex` без изменений

---

## Findings

### [medium] Dartdoc класса всё ещё про «ошибку чтения prefs»

- Где: `introduce_state.dart:9` — «Индекс текущего слайда, статус записи в prefs, ошибка чтения prefs»
- Что: комментарий поля `error` уже про запись. Сводка класса осталась старой
- Почему: читатель файла сначала видит шапку; controller по ней снова может решить, что Introduce читает prefs
- Статус: open
- Направление: в шапке заменить на «ошибка записи prefs» / «ошибка записи `onboardingSeen`»

### [medium] `readyToNavigate` расходится с `completed`

- Где: `introduce_state.dart:39` — `completed && !isCompleting`
- Что: без изменений с первого ревью. Проверка снимка `completed: true, isCompleting: true` даёт `readyToNavigate == false`
- Почему: при таком снимке smart не уйдёт на `/login`, повторный `complete()` по roadmap игнорируется
- Статус: open
- Направление: `readyToNavigate => completed` либо явный dartdoc защитной формулы + тест

### [medium] Нет зеркального теста `IntroduceState`

- Где: `test/src/features/onboarding/presentation/introduce/` — `introduce_state_test.dart` нет
- Что: нет проверки `initial()`, `isLastPage`, `readyToNavigate`
- Почему: getter’ы уже компилируются, контракт можно зафиксировать unit-тестом
- Статус: open

### [low] Формат dartdoc у поля `error`

- Где: `introduce_state.dart:22–25`
- Что: у `/// Ошибка записи` отступ 3 пробела вместо 4; в конце строки 25 хвостовые пробелы. `dart format` файл меняет
- Почему: расхождение со стилем соседних полей; format в CI/pre-commit поймает файл
- Статус: open
- Направление: выровнять отступ и прогнать `dart format`

### [low] Инвариант `pageIndex` не зафиксирован

- Где: поле `pageIndex`, `isLastPage => pageIndex == IntroduceSteps.lastIndex`
- Что: диапазон `0…lastIndex` в dartdoc не указан
- Статус: open

### [low] Комментарий `readyToNavigate` не называет маршрут

- Где: `introduce_state.dart:38` — «Можно идти дальше»
- Что: не сказано, что выход — `/login` после успешной записи
- Статус: open

### [low] Dartdoc `completed` слишком общий

- Где: `introduce_state.dart:28` — «Завершено onboarding?»
- Что: комментарий появился, но не сказано, что это успешная запись `onboardingSeen`, после которой smart уходит с экрана
- Почему: поле легко спутать с `isCompleting`
- Статус: open
- Направление: «Запись `onboardingSeen` прошла успешно; smart может уходить на Login»

### [info] Комментарии в `.freezed.dart` отстают от исходника

- Где: `introduce_state.freezed.dart:21` и `:240` — всё ещё «Ошибка чтения prefs»
- Что: исходник поля уже обновлён, codegen после правки комментария не перезапускали. На сборку не влияет
- Статус: open
- Направление: `dart run build_runner build --delete-conflicting-outputs` после правок dartdoc

### [info] Roadmap ещё помечает `introduce_state.dart` как пустой

- Где: `docs/roadmap.md` статус на 2026-12-24 и чеклист Introduce (`[ ]`)
- Статус: open (документация)

---

## Рекомендуемый порядок правок

1. Поправить шапку класса: ошибка записи, не чтения
2. Согласовать `readyToNavigate` с `completed` (или описать защитную формулу)
3. Выровнять dartdoc `error`, уточнить `completed` / `pageIndex` / `readyToNavigate`, прогнать format
4. Перегенерировать Freezed после комментариев
5. Добавить unit-тест state
6. Обновить статус в `docs/roadmap.md`
