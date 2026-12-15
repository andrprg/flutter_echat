# Ревью: `OnboardingRepositoryImpl` (2026-12-15)

Контекст: `lib/src/features/onboarding/data/repositories/onboarding_repository_impl.dart`  
Смежные: `onboarding_repository.dart`, `onboarding_local_datasource.dart`, `loading_controller.dart`  
Предыдущее: `codereview/2026-12-12-onboarding-local-datasource.md` (§ пустые repository-контракты)

## Итог

Класс-impl тонкий и корректный как прослойка datasource → domain: запись пробрасывает `Either`, чтение делегирует soft-fail. Блокеры — у Riverpod-провайдера: нет `part`/codegen, тип и имя API, нет `keepAlive`. Presentation всё ещё обходит repository.

---

## [critical] Нет `part` для Riverpod codegen

- Где: `onboarding_repository_impl.dart` — есть `@riverpod`, нет `part 'onboarding_repository_impl.g.dart';`; `.g.dart` отсутствует
- Что: без `part` генератор не подключит `_$…`, провайдер не соберётся / не зарегается
- Почему: правило `riverpod` / `architecture_echat` §6.2 — в каждом файле с аннотациями обязателен `part`
- Статус: fixed (см. rereview 2026-12-15)

## [high] Провайдер отдаёт concrete `Impl`, а не интерфейс

- Где: `OnboardingRepositoryImpl onboardingRepositoryImpl(Ref ref)`
- Что: тип возврата и имя — `…Impl` / `onboardingRepositoryImplProvider`
- Почему: по архитектуре consumers зависят от `OnboardingRepository`; override в тестах — через интерфейс (`FakeOnboardingRepository`). Пример в §6.4: `ChatRepository chatRepository(...)`
- Статус: частично fixed — тип `OnboardingRepository`; имя `…Impl` ещё open (rereview)

## [high] Нет `@Riverpod(keepAlive: true)`

- Где: аннотация `@riverpod` у провайдера репозитория
- Что: autoDispose-провайдер для repository
- Почему: repositories — singleton (`keepAlive: true`), как datasource и как в таблице §6.3
- Статус: fixed (см. rereview 2026-12-15)

## [high] Presentation обходит repository

- Где: `loading_controller.dart` — `ref.read(onboardingLocalDataSourceProvider)`
- Что: repository создан, но Loading (и, вероятно, будущий Introduce) читают datasource напрямую
- Почему: нарушает поток UI → Notifier → Repository → DataSource; datasource остаётся точкой входа presentation (замечание из ревью 2026-12-12, статус был open)
- Статус: fixed — Loading → `onboardingRepositoryImplProvider` (rereview)

## [medium] `ref.read` вместо `ref.watch` на datasource

- Где: `ref.read(onboardingLocalDataSourceProvider)` в теле repository-провайдера
- Что: зависимость не реактивная; при override/пересоздании datasource keepAlive-репозиторий может держать старый инстанс
- Почему: в §6.4 зависимости репозитория через `ref.watch`
- Статус: open

## [low] Лишний `async` / `await` в `isOnboardingSeen`

- Где: `Future<bool> isOnboardingSeen() async { return await _localDataSource…; }`
- Что: достаточно `=> _localDataSource.isOnboardingSeen();` (как у `setOnboardingSeen`)
- Почему: шум, одинаковый стиль делегирования
- Статус: open

## [info] Асимметрия `Future<bool>` vs `Either` — by design

- Где: контракт domain + impl
- Что: чтение без `Either`, запись с `Either<Failure, Unit>`
- Почему: soft-fail уже в datasource (снова Introduce при сбое prefs); запись должна всплывать в IntroduceController. Общее правило «repository → Either» сознательно ослаблено для read; зафиксировано в dartdoc domain
- Статус: wontfix (by design)

---

## Что ок

- `implements OnboardingRepository` — сигнатуры совпадают с domain
- Тонкий pass-through уместен: логика soft-fail / `TaskEither` уже в datasource
- `setOnboardingSeen` → `.run()` пробрасывает `Either` (исправляет [high] из ревью datasource про игнор `save`)
- DI через конструктор — тестируемо без Riverpod
- Нет Flutter/Firebase/UI в data-impl
- Импорты и слои не смешаны

## Рекомендуемый вид провайдера

```dart
part 'onboarding_repository_impl.g.dart';

@Riverpod(keepAlive: true)
OnboardingRepository onboardingRepository(Ref ref) {
  return OnboardingRepositoryImpl(
    ref.watch(onboardingLocalDataSourceProvider),
  );
}
```

После правки — `dart run build_runner build --delete-conflicting-outputs`, затем перевести `LoadingController` (и Introduce) на `onboardingRepositoryProvider`.
