# Проверка: `await ref.watch(versionProvider.future)` в `LoadingController.build`

Дата: 2026-12-22  
Контекст: пользователь заменил `ref.read(versionProvider).value ?? unknownVersion` на ожидание `future`.  
Файл: `lib/src/features/onboarding/presentation/loading/loading_controller.dart` строки 31–46.  
Смежно: `loading_controller_test.dart`, dartdoc класса, `docs/loading-screen-build-steps.md`.

Тесты контроллера: **11 passed, 2 failed**.  
Screen-тесты: **9 passed**. Analyzer по файлу: замечаний нет.

## Вердикт

На холодном старте версия теперь дожидается `PackageInfo`: `watch` + `await future` — правильная связка для `build()`. Первый снимок Start получает реальную строку, таймлайн по-прежнему стартует после `return`.

Контракт fallback `'—'` снят без замены: неготовый `AsyncLoading` больше не даёт `unknownVersion`, сбой `versionProvider` валит весь splash в `AsyncError`. Dartdoc класса всё ещё обещает fallback. Два unit-теста ждут старое поведение.

## Findings

### [medium] Сбой версии больше не даёт `'—'`, а валит splash

- Где: `loading_controller.dart` строки 33 и 42–44
- Что: `await ref.watch(versionProvider.future)` при ошибке `PackageInfo` бросает исключение. Общий `catch` оборачивает его в `Failure.unexpected`, smart показывает `TErrorView`.
- Почему: версия на splash — подпись, не условие навигации. Раньше сбой давал `'—'` и таймлайн шёл дальше. Сейчас пользователь не уйдёт с Loading, пока не нажмёт «Повторить». Тест «сбой versionProvider даёт unknownVersion» падает: `Failure.unexpected(error: Bad state: нет версии)`.
- Решение: ловить ошибку версии отдельно и подставлять `LoadingState.unknownVersion`; ошибку repository оставить в общем `catch`. Либо явно принять новый контракт: сбой версии = ошибка экрана — тогда обновить dartdoc, тесты и UX.
- Статус: open

### [medium] Dartdoc и тесты описывают старый fallback

- Где: dartdoc класса строки 16–18; `loading_controller_test.dart` тесты «версия ещё не готова — unknownVersion» и «сбой versionProvider даёт unknownVersion»
- Что: dartdoc: «если значения ещё нет или загрузка не удалась — unknownVersion». Код ждёт `future` и при ошибке бросает. Тест с `overrideWithValue(AsyncLoading())` зависает навсегда: `future` не завершается, через 30 с timeout; при dispose — `ProviderDisposedException`.
- Почему: документация и тесты расходятся с новым `build()`. Зелёный прогон больше не подтверждает контракт версии.
- Решение: dartdoc — «ждёт `versionProvider.future`». Тест «ещё не готова» заменить на ожидание: пока future висит, контроллер в `AsyncLoading`; после complete — реальная версия. Тест сбоя — либо `'—'`, либо `AsyncError`, в зависимости от выбранного контракта.
- Статус: open

### [low] `.g.dart` копирует устаревший dartdoc

- Где: `loading_controller.g.dart`
- Что: codegen повторяет текст «если значения ещё нет или загрузка не удалась».
- Почему: после правки dartdoc нужен `build_runner`, иначе generated-файл врёт.
- Статус: open

## Что в правке верно

- `ref.watch(versionProvider.future)` в начале `build()`, до первого `await` по смыслу watch уже стоит до ожидания флага — зависимость регистрируется сразу.
- Больше нет снимка по неготовому `.value`.
- Успешный путь: Start с `'1.2.3'`, таймлайн, Introduce/Login, invalidate — тесты зелёные.
- Пока контроллер ждёт версию, экран в `AsyncLoading` и показывает Start с `'—'` через `loadingWidget` — это нормально.

## Что проверить после выбора контракта ошибки версии

1. Холодный старт: Done показывает marketing version.
2. Пока `PackageInfo` грузится: кадр Start, без `TErrorView`.
3. Сбой версии: либо `'—'` и обычный таймлайн, либо явная ошибка + retry.
4. Оба unit-теста версии зелёные.
