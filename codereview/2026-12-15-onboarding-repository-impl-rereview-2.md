# Повторное ревью #2: `OnboardingRepositoryImpl` (2026-12-15)

Контекст: `lib/src/features/onboarding/data/repositories/onboarding_repository_impl.dart`  
Смежные: `onboarding_repository.dart`, `onboarding_local_datasource.dart`, `loading_controller.dart`, `introduce_controller.dart`, `onboarding_repository_impl.g.dart`  
Базовые: `codereview/2026-12-15-onboarding-repository-impl.md`, `…-rereview.md`

## Итог

Impl и провайдер в целевом виде: интерфейс, `keepAlive`, `ref.watch`, codegen `part`, Loading ходит через repository. Soft-fail чтения закреплён в repository (`Future<bool>`). Остались: устаревший dartdoc в `.g.dart`; контракт записи ссылается на ещё пустой `IntroduceController`.

---

## Статус предыдущих пунктов

| Пункт | Было | Сейчас |
| --- | --- | --- |
| Нет `part` / `.g.dart` | critical | **fixed** |
| Провайдер → concrete Impl | high | **fixed** |
| Нет `keepAlive` | high | **fixed** |
| Presentation обходит repository | high | **fixed** |
| Имя `…Impl` у провайдера | medium | **fixed** |
| `ref.read` вместо `ref.watch` | medium | **fixed** |
| Лишний `async`/`await` | low | **wontfix** — soft-fail с `fold` требует тела метода |
| Асимметрия bool / Either | info | **applied** — soft-fail в repository |

---

## [low] Лишний `async` / `await` в `isOnboardingSeen`

- Где: было тонкое делегирование в impl
- Что: после переноса soft-fail в repository нужен `fold` + лог — expression-body не подходит
- Статус: wontfix

## [low] Устаревший dartdoc в `.g.dart`

- Где: `onboarding_repository_impl.g.dart` — комментарии «Провайдер [OnboardingRepositoryImpl]»
- Что: в исходнике уже `[OnboardingRepository]`, сгенерированный файл не пересобран
- Почему: рассинхрон docs/IDE; не влияет на runtime
- Рекомендация: `dart run build_runner build --delete-conflicting-outputs`
- Статус: open

## [medium] Контракт записи ссылается на пустой Introduce

- Где: dartdoc class / domain — «обрабатывает IntroduceController»; `introduce_controller.dart` пустой
- Что: `setOnboardingSeen` готов, consumer ошибки записи ещё нет
- Почему: обещание в API/доках не закрыто кодом; soft-fail чтения уже используется Loading
- Рекомендация: при реализации Introduce — `fold` на `Either` (snackbar / retry), не глотать Failure
- Статус: open (вне класса-impl, но зафиксировано в его контракте)

## [info] Асимметрия `Future<bool>` vs `Either` — by design

- Где: domain + impl
- Что: чтение soft-fail → bool; запись → `Either<Failure, Unit>`
- Почему: осознанное ослабление «repository всегда Either» для UX cold-start
- Статус: **applied** — soft-fail перенесён в repository; datasource отдаёт сырой `TaskEither<Failure, Option<bool>>` (`loadOnboardingSeen`); Loading по-прежнему получает `Future<bool>`

---

## Что ок (после правки soft-fail)

- Datasource без UX-политики: только storage ↔ `Either` / `Option`
- Repository владеет soft-fail чтения и строгим `Either` записи
- `@Riverpod(keepAlive: true)` + возврат `OnboardingRepository` + `ref.watch`
- DI через конструктор — удобно для unit-тестов с fake datasource
- Слои: Loading → `onboardingRepositoryProvider` → impl → local datasource
