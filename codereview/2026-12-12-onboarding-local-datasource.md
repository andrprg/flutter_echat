# Ревью: `OnboardingLocalDataSource` (2026-12-12)

Контекст: `lib/src/features/onboarding/data/datasources/onboarding_local_datasource.dart`  
Смежные: `LocalStorage` (`TaskEither<Failure, …>`), пустые `onboarding_repository.dart` / `onboarding_repository_impl.dart`, roadmap §2.1.

## Итог

Декомпозиция на несколько типов **не нужна**. Чтение: `false` при отсутствии ключа **и** при `Failure` — by design (soft cold start). Критично остаётся запись: `setOnboardingSeen` игнорирует `Either` от `save`.

---

## [high] `isOnboardingSeen` превращает любую ошибку в `false`

- Где: `isOnboardingSeen`, `result.fold((_) => false, …)`
- Что: и отсутствие ключа, и `Failure` (I/O, битый JSON, неверный тип) дают `false`
- Почему: **продуктовое решение** — soft cold start: при сбое prefs снова Introduce, Loading не блокируется. Контракт зафиксирован в dartdoc. Отличать сбой от «ещё не смотрели» на этом экране не требуется
- Статус: wontfix (by design)

## [high] `setOnboardingSeen` игнорирует результат `save`

- Где: `await localStorage.save(true).run();` → `Future<void>`
- Что: `run()` возвращает `Either<Failure, Unit>`, значение никуда не идёт. `Future` завершается и при `Left`
- Почему: Introduce по roadmap пишет флаг и уходит на `/login`. Вызов выглядит успешным, флаг остаётся false → снова Introduce на холодном старте
- Статус: open

## [high] Нет `part` для Riverpod codegen

- Где: ранее отсутствовал `part 'onboarding_local_datasource.g.dart';`
- Статус: fixed — `part` и `.g.dart` на месте

## [medium] Небезопасный разбор bool

- Где: провайдер, `fromJson: (json) => json['seen'] as bool`
- Что: `as bool` падает на отсутствии поля и на не-bool. `LocalStorage` поймает как `convert`, но каст скрывает причину
- Почему: Freezed DTO на одно поле избыточен; достаточно явной проверки `is bool` с понятной ошибкой
- Статус: open

## [medium] Зависимость prefs через `ref.read`

- Где: `ref.read(sharedPreferencesProvider)` внутри keepAlive-провайдера
- Что: зависимость не через `ref.watch`. Override в тесте не пересоберёт datasource, если провайдер уже создан
- Статус: open

## [medium] Пустые domain/repository контракты

- Где: `onboarding_repository.dart`, `onboarding_repository_impl.dart` — пустые файлы
- Что: по architecture datasource не должен быть точкой входа для presentation; Loading/Introduce должны идти через `OnboardingRepository`
- Почему: без repository Either некуда пробрасывать, контроллеры рискуют читать datasource напрямую
- Статус: open

## [low] Публичное поле `localStorage`

- Где: `final LocalStorage<bool> localStorage`
- Что: снаружи можно писать в prefs в обход `setOnboardingSeen` (в том числе `false`)
- Статус: open

## [low] Dartdoc datasource описывает экран и неполный контракт

- Где: комментарии к `isOnboardingSeen` / `setOnboardingSeen`
- Что: «вызывает Introduce» — перевёрнутая зависимость; data-слой не должен знать кнопки UI. Контракт ошибок не описан
- Статус: open

## [low] Ключ `'onboarding_seen'` — строковый литерал в провайдере

- Где: тело `onboardingLocalDataSource`
- Что: именованная константа рядом с провайдером проще для тестов и поиска
- Статус: open

---

## Что ок

- Класс тонкий: чтение и запись одного флага, без Firebase и без UI
- Инъекция `LocalStorage` через конструктор — тестируемо без Riverpod
- `setOnboardingSeen()` без аргумента совпадает с roadmap (Introduce только `true`)
- `keepAlive: true` уместен
- Обёртка `{'seen': bool}` согласована с `LocalStorage` (значение всегда JSON-map)

## Декомпозиция

Не дробить файл.

| Не делать | Почему |
| --- | --- |
| abstract datasource + `*_impl` | интерфейс фичи — `OnboardingRepository`; datasource один и локальный |
| Freezed DTO `OnboardingSeenDto` | одно поле `seen`, маппинг в entity не нужен |
| use case | логика не переиспользуется между фичами |
| отдельный `*_provider.dart` | сборка storage рядом с классом читается целиком |

Сигнатуры, чтобы `Either` доходил до repository:

```dart
TaskEither<Failure, bool> isOnboardingSeen() => localStorage.load().map(
  (option) => option.match(() => false, (seen) => seen),
);

TaskEither<Failure, Unit> setOnboardingSeen() => localStorage.save(true);
```

`onboarding_repository_impl` — тонкий: `.run()` и `Either` наружу. Политика «при сбое чтения снова показать Introduce» — в `LoadingController`, не молча в datasource.
