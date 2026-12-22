# Правка: навигация LoadingScreen при уже готовом destination

Дата: 2026-12-22  
Контекст: закрытие finding «`ref.listen` без `fireImmediately`». Предыдущие логи — `2026-12-22-loading-presentation-expert-review.md`, `docs/loading-screen-listen.md`.  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_screen.dart`
- `test/src/features/onboarding/presentation/loading/loading_screen_test.dart`
- `docs/loading-screen-listen.md`

Analyzer: замечаний нет. Screen-тесты: **10 passed**.

## Вердикт

Пункт закрыт. В Riverpod 3.5 у `ref.listen` в `build` нет `fireImmediately` (так и задумано в SDK). Эквивалент: `listen` на следующие изменения плюс проверка текущего `asyncState`. Переход через `addPostFrameCallback`, чтобы `goNamed` не вызывался из `build`.

## Findings

### [low] `ref.listen` без `fireImmediately`

- Где: `loading_screen.dart`
- Что: callback срабатывал только на следующее изменение. Если виджет подписался уже с готовым `destination`, splash мог остаться на месте.
- Почему: `ref.listen` в `ConsumerWidget.build` в Riverpod 3 не принимает `fireImmediately`.
- Решение: `_goIfReady` по `next` из `listen` и по текущему `asyncState`; `goNamed` после кадра.
- Статус: fixed

### [info] Документация listen приведена к Riverpod 3

- Где: `docs/loading-screen-listen.md`
- Что: раньше рекомендовался `fireImmediately: true` у `ref.listen` в `build` — такой параметр в этой версии SDK не компилируется.
- Статус: fixed
