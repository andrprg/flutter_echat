# Ревью заново: `OnboardingLocalDataSource` (2026-12-12)

Контекст: `lib/src/features/onboarding/data/datasources/onboarding_local_datasource.dart` (актуальная версия после soft cold start).  
Смежные: `LocalStorage`, пустые `onboarding_repository.dart` / `*_impl.dart`, roadmap §2.1.

## Итог

Класс по размеру ок, декомпозиция не нужна. Чтение (`false` при отсутствии ключа **и** при ошибке) — **by design**. Запись и мелкие замечания в datasource — **fixed**. Open: пустой repository, тесты.

---

## [high] `setOnboardingSeen` игнорирует результат `save`

- Где: было `await localStorage.save(true).run();` → `Future<void>`
- Что: сделано `TaskEither<Failure, Unit> setOnboardingSeen() => _localStorage.save(true)`
- Статус: fixed

## [medium] Пустые domain/repository

- Где: `onboarding_repository.dart`, `onboarding_repository_impl.dart`
- Что: файлы пустые; presentation пока некуда подключаться по слоям
- Почему: по architecture UI → Repository → DataSource. Пока контракта нет, риск прямого `ref.read(onboardingLocalDataSourceProvider)` из smart
- Статус: open

## [medium] Небезопасный `fromJson`

- Где: было `json['seen'] as bool`
- Что: `_seenFromJson` с проверкой `is bool` и `FormatException`
- Статус: fixed

## [medium] Нет тестов datasource

- Где: `test/src/features/onboarding/...` отсутствует
- Что: нет покрытия soft-read (`none`/`Left` → false, `Right(true)` → true) и записи
- Статус: open

## [low] Публичное поле `localStorage`

- Где: было `final LocalStorage<bool> localStorage`
- Что: `_localStorage`
- Статус: fixed

## [low] Dartdoc `setOnboardingSeen` про UI

- Где: было «Вызывает Introduce…»
- Что: «Пишет `true` после завершения Introduce…»; ошибка — в IntroduceController
- Статус: fixed

## [low] `ref.read` для prefs в keepAlive

- Где: было `ref.read(sharedPreferencesProvider)`
- Что: `ref.watch(sharedPreferencesProvider)`
- Статус: fixed

## [low] Ключ `'onboarding_seen'` — литерал

- Где: тело провайдера
- Что: `const _onboardingSeenKey`
- Статус: fixed

---

## Что ок / by design

| Решение | Оценка |
| --- | --- |
| `isOnboardingSeen`: `Left` / `none` → `false` | by design, soft cold start; dartdoc это фиксирует |
| Тонкий класс без Firebase / UI | ок |
| Инъекция `LocalStorage` в конструктор | тестируемо без Riverpod |
| `setOnboardingSeen()` без аргумента (только `true`) | совпадает с roadmap |
| `keepAlive: true` | ок для data-синглтона |
| JSON-обёртка `{'seen': bool}` | вынужденная из API `LocalStorage`; отдельный bool-store не нужен |
| `part` + codegen | на месте |

## Декомпозиция

Не дробить. Не нужен abstract datasource, Freezed DTO, use case, отдельный `*_provider.dart`.

Сигнатуры на следующий шаг:

```dart
// чтение — оставляем Future<bool> (политика продукта)
Future<bool> isOnboardingSeen();

// запись — либо пробрасываем Either
TaskEither<Failure, Unit> setOnboardingSeen();
// либо Future<Either<Failure, Unit>> после .run()
```

Repository тонкий: чтение проксирует bool; запись отдаёт `Either` в Introduce.
