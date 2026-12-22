# Проверка dartdoc: `loading_controller.dart`

Дата: 2026-12-22  
Контекст: сверка описания `LoadingController` с фактическим `build()`, таймлайном и smart.  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_controller.dart`
- смежно: `loading_state.dart`, `loading_screen.dart`, `version_provider.dart`, `onboarding_repository.dart`

## Вердикт

Каркас описания верный: холодный старт, фазы Start → Middle → Done, destination Introduce/Login, навигация в smart. Фактические источники данных и порядок шагов в тексте расходятся с кодом.

**Правка 2026-12-22:** dartdoc класса и `_runTimeline` приведены к фактическому потоку. Поведение чтения версии (`ref.read` + fallback `'—'`) не менялось.

## Findings

### [medium] Версия читается не через repository

- Где: `loading_controller.dart` строки 16–17; код строки 26–29
- Что: dartdoc: «Читает версию приложения и флаг онбординга через repository». В коде версия — `ref.read(versionProvider).value`, флаг — `onboardingRepositoryProvider.isOnboardingSeen()`.
- Почему: читатель ищет версию в `OnboardingRepository`; там её нет. Источник версии — `utils/device/version_provider.dart` (`PackageInfo.version`).
- Решение: в dartdoc разделить источники: `versionProvider` и `OnboardingRepository`.
- Статус: fixed

### [medium] Описание обещает версию приложения, код часто кладёт `'—'`

- Где: `loading_controller.dart` строка 26; `version_provider.dart` — autoDispose `Future`; в `lib/` больше никто не читает `versionProvider`
- Что: dartdoc говорит «читает версию приложения». Код берёт только текущий `.value`. Если `Future` ещё не готов или упал — `LoadingState.unknownVersion` (`'—'`). Подписки (`watch`/`listen`) нет, снимок версии после `build()` не обновляется.
- Почему: на холодном старте `PackageInfo` почти всегда ещё грузится, splash покажет `'—'`. Тесты контроллера подменяют уже готовый `AsyncData('1.2.3')` либо явно проверяют fallback. Документация `docs/loading-screen-build-steps.md` тоже пишет «реальная версия» на шаге 2.
- Решение: дождаться `versionProvider.future` (или `watch`) и только потом фиксировать версию; в dartdoc указать fallback `'—'`.
- Статус: open — dartdoc теперь описывает fallback; код по-прежнему берёт только `.value`

### [low] Не описан порядок `build()` и пауза после Done

- Где: dartdoc класса, строки 16–20; `_runTimeline`, строки 41–50
- Что: текст: прочитал данные → продвинул фазы → выставил destination. Код: `build()` сначала возвращает Start с версией и `onboardingSeen`, таймлайн стартует после публикации снимка (`Future(() => _runTimeline(...))`). Destination появляется не вместе с фазой Done, а после `LoadingTimings.doneHold`.
- Почему: по описанию можно ждать `destination` в том же снимке, что и `phase == done`. Тест таймлайна проверяет обратное: на Done `readyToNavigate == false`.
- Решение: в dartdoc класса указать начальный снимок Start; в `_runTimeline` — паузу `doneHold` перед destination.
- Статус: fixed

### [low] Не описаны fallback флага и путь ошибки `build()`

- Где: dartdoc класса; `build()` строки 35–38; `OnboardingRepository.isOnboardingSeen`
- Что: repository при сбое чтения возвращает `false` (снова Introduce). Иное исключение в `build()` становится `Failure` и `AsyncError`; smart показывает `TErrorView`. Dartdoc контроллера об этом молчит. Контракт soft-fail есть у `LoadingState` и repository.
- Почему: без этого кажется, что любой сбой prefs валит splash, либо что `build()` всегда успешен.
- Решение: одна фраза: soft-fail флага → `false`; прочий сбой `build()` → `AsyncError` с `Failure`.
- Статус: fixed

### [info] Навигация smart чуть шире, чем «по readyToNavigate»

- Где: dartdoc строка 19–20; `loading_screen.dart` строки 31–35
- Что: smart уходит при `phase == done && readyToNavigate && destination != null`. Геттер `readyToNavigate` уже равен `destination != null`. На практике destination ставится только после Done, поэтому формулировка dartdoc по смыслу верна.
- Статус: open (не блокер; формулировка dartdoc оставлена по контракту `readyToNavigate`)

## Что в описании совпадает с кодом

- Экран Loading, холодный старт.
- Фазы `start → middle → done` по `LoadingTimings`.
- `destination`: видели онбординг → Login, иначе Introduce.
- Контроллер сам не навигирует; маршрут выбирает smart.
- Комментарий `_runTimeline` («продвигает фазы splash и выставляет destination») по смыслу верен, без паузы `doneHold`.
