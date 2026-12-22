# Повторная проверка dartdoc: `loading_controller.dart`

Дата: 2026-12-22  
Контекст: сверка dartdoc с текущим `build()`, `_readVersion()` и таймлайном после ожидания `versionProvider.future`.  
Предыдущие логи: `2026-12-22-loading-controller-dartdoc.md`, `2026-12-22-loading-controller-version-watch.md`.  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_controller.dart`
- смежно: `loading_controller.g.dart`, `loading_state.dart`, `loading_screen.dart`, `loading_controller_test.dart`

Analyzer по файлу: замечаний нет.  
Тесты контроллера: **10 passed, 1 failed** — «версия ещё не готова — unknownVersion» (timeout 30 с: `future` не завершается). Тест «сбой versionProvider даёт unknownVersion» зелёный.

## Вердикт

Таймлайн, флаг онбординга, destination и путь ошибки `build()` в dartdoc класса совпадают с кодом. Описание версии устарело: класс всё ещё говорит про «текущий снимок» и `unknownVersion`, если значения ещё нет. Код ждёт `versionProvider.future`; `'—'` ставится только в `_readVersion` при сбое. Dartdoc `_readVersion` ближе к коду и расходится с dartdoc класса.

**Правка 2026-12-22:** dartdoc класса и `_readVersion` приведены к ожиданию `versionProvider.future` и fallback только при сбое. Отступ `_readVersion` выровнен. `.g.dart` перегнан. Тест «версия ещё не готова — unknownVersion» не менялся.

## Findings

### [medium] Dartdoc класса описывает снимок версии, код ждёт `future`

- Где: dartdoc класса, строки 16–18; код `build()` строка 33 и `_readVersion()` строки 48–54
- Что: текст: «`[build]` берёт текущий снимок `[versionProvider]`: если значения ещё нет или загрузка не удалась — `[LoadingState.unknownVersion]`». Код: `await _readVersion()`, внутри `await ref.watch(versionProvider.future)`. Пока `Future` не завершился, провайдер остаётся в `AsyncLoading`; smart показывает Start с `'—'` через `loadingWidget`. `unknownVersion` в снимок контроллера попадает только из `catch` в `_readVersion`.
- Почему: читатель ждёт мгновенный fallback при неготовой версии. На деле `build()` висит, пока `PackageInfo` не ответит. Тест «версия ещё не готова — unknownVersion» это подтверждает: timeout, затем `ProviderDisposedException`.
- Решение: в dartdoc класса написать, что `build()` ждёт `versionProvider.future`; при сбое — `LoadingState.unknownVersion`. Убрать «текущий снимок» и «если значения ещё нет».
- Статус: fixed — dartdoc: «ждёт `[versionProvider]` (`future`); при сбое загрузки — `unknownVersion`»

### [medium] Dartdoc класса и `_readVersion` противоречат друг другу

- Где: dartdoc класса строки 16–18; dartdoc `_readVersion` строка 48
- Что: класс — снимок и fallback, если значения нет. `_readVersion` — «Ждёт `[versionProvider]`; при сбое — `[LoadingState.unknownVersion]`». Код совпадает со вторым текстом.
- Почему: два соседних комментария задают разный контракт версии. После правки класса оба должны говорить одно и то же.
- Решение: выровнять формулировку класса с `_readVersion`; в `_readVersion` можно уточнить `versionProvider.future`.
- Статус: fixed — оба текста: ждёт `[versionProvider]` (`future`); при сбое — `unknownVersion`

### [low] `.g.dart` копирует устаревший dartdoc класса

- Где: `loading_controller.g.dart` строки 11–24, 29–42, 45–58, 80–93
- Что: codegen повторяет «берёт текущий снимок… если значения ещё нет или загрузка не удалась».
- Почему: после правки dartdoc нужен `build_runner`, иначе generated-файл врёт.
- Решение: после правки исходника перегнать codegen.
- Статус: fixed — `build_runner` скопировал новый dartdoc

### [low] Метод `_readVersion` без отступа класса

- Где: `loading_controller.dart` строки 48–55
- Что: dartdoc и сигнатура `_readVersion` стоят с нулевой колонки, тело тоже съехало. Соседние методы с отступом в два пробела.
- Почему: визуально метод выпадает из класса; `dart format` это поправит. К смыслу dartdoc не относится, но комментарий сейчас висит над «сломанным» объявлением.
- Решение: выровнять отступ (`dart format`).
- Статус: fixed — метод с отступом класса

### [info] Навигация smart чуть шире, чем «по readyToNavigate»

- Где: dartdoc класса строки 24–25; `loading_screen.dart` строки 31–35
- Что: smart уходит при `phase == done && readyToNavigate && destination != null`. Геттер `readyToNavigate` уже равен `destination != null`. Destination ставится только после Done, поэтому формулировка по смыслу верна.
- Статус: open (не блокер; формулировка оставлена по контракту `readyToNavigate`)

## Статус findings с прошлых логов

| Finding | Было | Сейчас |
| --- | --- | --- |
| Версия читается не через repository | medium / fixed | **fixed** |
| Описание обещает версию, код часто кладёт `'—'` из `.value` | medium / open | **снято по коду** — теперь `await future`; dartdoc класса всё ещё про снимок |
| Не описан порядок `build()` и пауза после Done | low / fixed | **fixed** |
| Не описаны fallback флага и путь ошибки `build()` | low / fixed | **fixed** |
| Сбой версии валит splash в `AsyncError` | medium / open (version-watch) | **fixed в коде** — `_readVersion` ловит сбой и возвращает `'—'`; dartdoc класса это уже обещает, но вместе с устаревшим «значения ещё нет» |
| Dartdoc и тесты описывают старый fallback «ещё не готова» | medium / open | **частично** — dartdoc класса fixed; тест «ещё не готова» всё ещё open |
| `.g.dart` копирует устаревший dartdoc | low / open | **fixed** |

## Что в описании совпадает с кодом

- Экран Loading, холодный старт.
- Флаг онбординга через repository; при сбое чтения repository возвращает `false`.
- Первый снимок: `LoadingState.initial` с фазой Start, версией и флагом; таймлайн после публикации.
- Фазы `start → middle → done` по `LoadingTimings`, затем `doneHold`, затем `destination`.
- Видели онбординг → Login, иначе Introduce.
- Контроллер сам не навигирует; маршрут выбирает smart.
- Прочий сбой `build()` → `Failure` в ошибке провайдера.
- `_runTimeline`: фазы Start → Middle → Done, после `doneHold` — destination.
- `_readVersion`: ждёт версию; при сбое — `unknownVersion`. Сбой версии больше не валит splash (тест зелёный).
- Язык dartdoc — русский; ссылки `[build]`, `[versionProvider]`, `[LoadingState.*]`, `[LoadingTimings]`, `[Failure]` на месте.
