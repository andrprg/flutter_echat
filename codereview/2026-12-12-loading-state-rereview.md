# Code review (повторно): `loading_state.dart`

Дата: 2026-12-12  
Контекст: повторное ревью после правок; предыдущий лог — `2026-12-12-loading-state.md`  
Файл: `lib/src/features/onboarding/presentation/loading/loading_state.dart`

## Вердикт

Модель стала проще: убран отдельный `bool readyToNavigate`, soft-fail без `Failure?` задокументирован. **Файловую декомпозицию по-прежнему не делать.**

Главные проблемы новой версии: **`readyToNavigate` как значение `LoadingPhase` смешивает анимацию и навигацию**, а **`loading_state.freezed.dart` не перегенерирован** и всё ещё описывает старый `bool readyToNavigate`.

**Исправлено (2026-12-12):** enum снова `start | middle | done`; готовность — геттер `readyToNavigate => destination != null`; добавлен `LoadingState.initial`; Freezed перегенерирован.

## Статус прошлого ревью

| Finding | Было | Сейчас |
| --- | --- | --- |
| Дублирование `bool readyToNavigate` + `destination` | open | частично: bool убран; сигнал «можно уходить» перенесён в enum phase |
| Нет `Failure?` | open → в логе уже fixed | **fixed** — dartdoc state + soft-fail datasource |
| `bool? onboardingSeen` | open | open (комментарий ок) |
| Нет `initial` | open | open |
| `AppRoute` в state | accepted | без изменений |

## Findings (новое)

### [high] Сгенерированный Freezed устарел

- Где: `loading_state.freezed.dart` vs `loading_state.dart`
- Что: source больше не имеет поля `readyToNavigate: bool`, но `.freezed.dart` всё ещё генерирует `bool get readyToNavigate`, конструктор с `@Default(false)`, `copyWith` / `when` с этим параметром.
- Почему: код не соберётся / анализатор будет ругаться, пока не прогнать `dart run build_runner build --delete-conflicting-outputs`.
- Статус: fixed

### [medium] `LoadingPhase.readyToNavigate` — не фаза анимации

- Где: `enum LoadingPhase { …, readyToNavigate }`
- Что: enum описан как «фаза splash-анимации» (Start → Middle → Done по макету / `roadmap` §2.1). `readyToNavigate` — это событие навигации smart, не кадр UI. Dartdoc класса говорит: «когда задан [destination], smart уходит» — то есть готовность уже выражена через `destination != null`.
- Почему:
  - dumb-view получит лишнюю «фазу» без макета (что рисовать на `readyToNavigate`? то же, что Done?);
  - снова два сигнала: `phase == readyToNavigate` и `destination != null` могут разойтись;
  - roadmap: анимация только Start→Middle→Done; навигация после Done.
- Решение: enum = `start | middle | done`; геттер `readyToNavigate => destination != null`.
- Статус: fixed

### [low] Трёхсостояние `bool? onboardingSeen`

- Где: `bool? onboardingSeen`
- Что: `null` / `true` / `false` по-прежнему; комментарий ясный, soft-fail → `false` согласован с datasource.
- Почему: не блокер; явный enum статуса — только если контроллер усложнится.
- Статус: accepted

### [low] Нет `LoadingState.initial`

- Где: factory `LoadingState`
- Что: нет `LoadingState.initial({required String version})` → `phase: start`, `onboardingSeen: null`, `destination: null`.
- Почему: удобно для `Notifier.build()`; иначе defaults размажутся по контроллеру.
- Решение: добавлен `LoadingState.initial({required String version})`.
- Статус: fixed

### [info] Документация soft-fail

- Где: dartdoc `LoadingState` (нет поля ошибки)
- Что: явно зафиксирован контракт splash без баннера.
- Статус: accepted / fixed относительно прошлого medium

### [info] Импорт `AppRoute`

- Без изменений — ок.
- Статус: accepted

## Декомпозиция

Не нужна. Достаточно:

1. Убрать `LoadingPhase.readyToNavigate`.
2. Считать «можно уходить» = `destination != null` (опционально геттер).
3. Перегенерировать Freezed.
4. (Опционально) добавить `initial`.

Sealed-union / отдельные файлы — избыточно для текущего объёма.
