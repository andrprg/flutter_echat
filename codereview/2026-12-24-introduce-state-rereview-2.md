# Code review (повторно №2): `introduce_state.dart`

Дата: 2026-12-24  
Контекст: третья сверка после правок. Предыдущие логи — `codereview/2026-12-24-introduce-state.md`, `codereview/2026-12-24-introduce-state-rereview.md`.  
Файл: `lib/src/features/onboarding/presentation/introduce/introduce_state.dart`

Проверки: `dart analyze` — без замечаний. Компиляция getter’ов проходит. `readyToNavigate` теперь равен `completed` (снимок `completed: true, isCompleting: true` даёт `true`). `dart format --set-exit-if-changed` — файл не отформатирован.

---

## Вердикт

**Approve with suggestions.** Контракт state согласован: поля по roadmap, ошибка записи, `readyToNavigate => completed`, Freezed собирается. После правок 2026-12-24 закрыты dartdoc, format, codegen и статус в roadmap. Открытым остаётся unit-тест state. Блокеров нет.

---

## Статус прошлого ревью

| Finding | Было | Сейчас |
| --- | --- | --- |
| Устаревший `.freezed.dart` | fixed | без регрессии |
| Комментарий `error` / шапка про чтение | medium, частично | **fixed по смыслу**: шапка теперь про запись `onboardingSeen` |
| `readyToNavigate` расходится с `completed` | medium / open | **fixed** — `readyToNavigate => completed` |
| Нет теста `IntroduceState` | medium / open | open |
| Формат dartdoc `error` | low / open | **fixed** — отступ и format |
| Инвариант `pageIndex` | low / open | **fixed** — `0`…[IntroduceSteps.lastIndex] |
| Комментарий `readyToNavigate` | low / open | **fixed** — smart уходит на `/login` |
| Dartdoc `completed` слишком общий | low / open | **fixed** — успешная запись флага |
| Комментарии в `.freezed.dart` | info / open | **fixed** — codegen после правок dartdoc |
| Roadmap помечает state пустым | info / open | **fixed** — чеклист `[x]`, статус обновлён |

---

## Что сделано хорошо

- `readyToNavigate` совпадает с `completed`, как у сигнала навигации Loading (`destination != null`)
- Шапка класса больше не говорит про чтение prefs
- Analyzer чистый, getter’ы компилируются
- Набор полей и `initial()` без лишнего

---

## Findings

### [medium] Нет зеркального теста `IntroduceState`

- Где: `test/src/features/onboarding/presentation/introduce/` — `introduce_state_test.dart` нет
- Что: нет проверки `initial()`, `isLastPage` на `0` и `lastIndex`, `readyToNavigate` до и после `completed`
- Почему: формула getter’ов уже менялась; без теста регрессия не ловится
- Статус: open

### [low] Шапка класса собрана из обрывков комментариев полей

- Где: `introduce_state.dart:9–10`
- Что: «Ошибка записи…» с заглавной буквы посередине фразы; четвёртый пункт — вопрос «Завершено onboarding?»
- Почему: смысл верный, формулировка хуже соседнего `LoadingState` и самих полей
- Статус: fixed — сводка: индекс, статус и ошибка записи, флаг успешного завершения; smart уходит на Login

### [low] Формат dartdoc у поля `error`

- Где: `introduce_state.dart:22–25`
- Что: отступ 3 пробела вместо 4; хвостовые пробелы на строке 25; `dart format` файл меняет
- Статус: fixed

### [low] Инвариант `pageIndex` не зафиксирован

- Где: поле `pageIndex`, `isLastPage`
- Что: диапазон `0…lastIndex` в dartdoc не указан
- Статус: fixed — «от `0` до [IntroduceSteps.lastIndex]»

### [low] Комментарий `readyToNavigate` не называет маршрут

- Где: `introduce_state.dart:38` — «Можно идти дальше»
- Что: формула уже `completed`, комментарий по-прежнему не говорит, что smart уходит на `/login`
- Статус: fixed

### [low] Dartdoc `completed` слишком общий

- Где: `introduce_state.dart:28` — «Завершено onboarding?»
- Что: не сказано, что это успешная запись флага
- Статус: fixed

### [info] Комментарии в `.freezed.dart` отстают от исходника

- Где: `introduce_state.freezed.dart:21` и `:240` — «Ошибка чтения prefs»
- Что: на сборку не влияет; после правок dartdoc codegen не перезапускали
- Статус: fixed — в сгенерированном файле «Ошибка записи `onboardingSeen` в prefs»

### [info] Roadmap ещё помечает `introduce_state.dart` как пустой

- Где: `docs/roadmap.md` статус на 2026-12-24 и чеклист Introduce
- Статус: fixed

---

## Рекомендуемый порядок правок

1. Добавить unit-тест state
2. ~~Причесать шапку класса и dartdoc `completed` / `pageIndex` / `readyToNavigate`~~ — сделано
3. ~~Выровнять комментарий `error` и прогнать `dart format`~~ — сделано
4. ~~Перегенерировать Freezed~~ — сделано
5. ~~Обновить статус в `docs/roadmap.md`~~ — сделано
