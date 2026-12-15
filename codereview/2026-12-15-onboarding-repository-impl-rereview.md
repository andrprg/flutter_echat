# Повторное ревью: `OnboardingRepositoryImpl` (2026-12-15)

Контекст: `lib/src/features/onboarding/data/repositories/onboarding_repository_impl.dart`  
Смежные: `loading_controller.dart`, `onboarding_repository_impl.g.dart`  
Базовое ревью: `codereview/2026-12-15-onboarding-repository-impl.md`

## Итог

Критичные блокеры сняты: есть `part` + codegen, `keepAlive`, тип возврата — интерфейс, Loading ходит через repository. Остались имя провайдера (`…Impl`), `ref.read` vs `ref.watch` и мелкий стиль.

---

## Статус пунктов первого ревью

| Пункт | Было | Сейчас |
| --- | --- | --- |
| Нет `part` / `.g.dart` | critical | **fixed** |
| Провайдер отдаёт concrete Impl | high | **fixed** — тип и имя `onboardingRepository` |
| Нет `keepAlive` | high | **fixed** |
| Presentation обходит repository | high | **fixed** — `LoadingController` → `onboardingRepositoryImplProvider` |
| `ref.read` вместо `ref.watch` | medium | **open** |
| Лишний `async`/`await` | low | **open** |
| Асимметрия bool / Either | info | wontfix |

---

## [medium] Имя провайдера и dartdoc всё ещё `…Impl`

- Где: `onboardingRepositoryImpl` → `onboardingRepositoryImplProvider`; комментарий «Провайдер [OnboardingRepositoryImpl]»
- Что: тип API — интерфейс, публичное имя — concrete. Consumers и тесты видят `…ImplProvider`
- Почему: §6.4 — `chatRepository` / `ChatRepository`, без суффикса Impl в имени провайдера
- Статус: fixed — провайдер `onboardingRepository` / dartdoc на `[OnboardingRepository]`

## [medium] `ref.read` вместо `ref.watch` на datasource

- Где: `ref.read(onboardingLocalDataSourceProvider)` в `onboardingRepositoryImpl`
- Что: keepAlive-репозиторий не переподпишется на override/пересоздание datasource
- Почему: зависимости repository в архитектуре через `ref.watch`
- Статус: open

## [low] Лишний `async` / `await` в `isOnboardingSeen`

- Где: строки 19–21
- Что: можно `=> _localDataSource.isOnboardingSeen();` как у `setOnboardingSeen`
- Статус: open

## [low] Dartdoc провайдера ссылается на Impl

- Где: `/// Провайдер [OnboardingRepositoryImpl].`
- Что: провайдер типизирован как `OnboardingRepository`
- Статус: fixed — `/// Провайдер [OnboardingRepository] (\`keepAlive\`).`

---

## Что ок после правок

- `part` + сгенерированный `.g.dart` на месте
- `@Riverpod(keepAlive: true)` + возврат `OnboardingRepository`
- Loading больше не трогает datasource напрямую
- Класс-impl по-прежнему тонкий и соответствует domain
- Dartdoc класса на русском, слои не смешаны
