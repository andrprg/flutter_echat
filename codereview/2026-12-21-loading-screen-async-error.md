# LoadingScreen: обработка `AsyncError` и retry

Дата: 2026-12-21  
Контекст: разбор, как в `LoadingScreen.build` показать ошибку загрузки и retry. Предыдущий лог — `2026-12-21-loading-screen-view-rereview.md`.  
Файлы:

- `lib/src/features/onboarding/presentation/loading/loading_screen.dart`
- смежно: `loading_controller.dart`, `failures.dart`, `t_error_banner_widget.dart`

Код экрана на момент записи ещё не менялся: `AsyncError` по-прежнему сворачивается в фазу Start.

## Вердикт

Ошибку нужно разобрать в smart до сборки `LoadingView`. Канал — ошибка загрузки экрана: текст на месте контента и `onRetry`. Глобальный баннер (`TErrorBannerWidget`) для этого не подходит: он для неудачного действия, когда экран уже на месте.

`listen` оставить: при ошибке `next.value == null`, перехода не будет. После успешного retry таймлайн снова дойдёт до `destination`.

`LoadingView` не менять: контракт фаза / версия / размеры логотипа. Для ошибки нужен отдельный dumb-виджет.

## Findings

### [medium] `AsyncError` контроллера скрыт под фазой Start

- Где: `loading_screen.dart` — `AsyncError() => LoadingPhase.start` и `'—'`
- Что: оба `switch` сворачивают ошибку в тот же кадр, что и загрузку. Сообщения и retry нет.
- Почему: правило слоёв — UI показывает `Failure.displayMessage` и `onRetry`. Сейчас экран застынет на Start без навигации.
- Решение: в `build` сначала `watch` и `listen`, затем при `AsyncError` вернуть экран ошибки. Для `AsyncLoading` оставить Start и `'—'`. Для `AsyncData` брать `value.phase` и `value.version`.
- Статус: open

### [medium] Нет dumb-виджета ошибки загрузки экрана

- Где: в `shared/widgets` есть `TErrorBannerWidget`, виджета ошибки загрузки нет. В архитектуре он назван `ErrorView`.
- Что: smart некуда отдать `message` и `onRetry`.
- Почему: по `file-naming` нужен класс `TErrorView`, файл `t_error_view.dart`. Props: `message`, `onRetry`. Без Riverpod и без `Failure`. Кнопка — существующий `TButtonWidget` с подписью «Повторить».
- Статус: fixed — добавлен `lib/src/shared/widgets/t_error_view.dart` (`TErrorView`: `message`, `onRetry`, `retryLabel`). `LoadingScreen` пока его не использует.

### [medium] Контроллер: `Exception` и `Failure` обрабатываются неполно

- Где: `loading_controller.dart` — `on Exception` и `on Object`
- Что: `Exception` оборачивается в `Failure.unexpected` без сохранения стека. `on Object` уже кладёт `Failure.unexpected(e)` со стеком, поэтому `Error` больше не уходит сырым. Готовый `Failure` не `Exception`, попадает в `on Object` и оборачивается повторно в `UnexpectedFailure`.
- Почему: UI должен стабильно видеть `error is Failure` и исходный тип (`NetworkFailure`, `AuthFailure`). Стек нужен для отладки.
- Решение:

```dart
} on Failure catch (failure, st) {
  Error.throwWithStackTrace(failure, st);
} on Object catch (e, st) {
  Error.throwWithStackTrace(Failure.unexpected(e), st);
}
```

- Статус: open

## Как обработать ошибку и retry в `LoadingScreen`

Порядок в `build`:

1. `watch` breakpoint и `loadingControllerProvider`.
2. Зарегистрировать `listen` для навигации.
3. Если `AsyncError` — показать экран ошибки и выйти.
4. Иначе собрать `LoadingView`.

Текст:

```dart
error is Failure ? error.displayMessage : 'Неизвестная ошибка'
```

Retry:

```dart
() => ref.invalidate(loadingControllerProvider)
```

`invalidate` пересоздаёт контроллер, снова вызывает `build()` и запускает splash заново.

Нужны импорты `failures.dart` и `t_error_view.dart`. Ветки `AsyncError() => LoadingPhase.start` из текущих `switch` убрать: до них ошибка уже обработана.

Пример smart:

```dart
if (asyncState case AsyncError(:final error)) {
  final message =
      error is Failure ? error.displayMessage : 'Неизвестная ошибка';
  return Scaffold(
    body: TErrorView(
      message: message,
      onRetry: () => ref.invalidate(loadingControllerProvider),
    ),
  );
}
```

Минимальный dumb-вид:

```dart
class TErrorView extends StatelessWidget {
  const TErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;
  // Center → Text(message) + TButtonWidget(label: 'Повторить', onTap: onRetry)
}
```

## Проверка после правки

1. Обычный старт: Start → Middle → Done → переход.
2. `AsyncError(Failure.unexpected(...))`: текст «Что-то пошло не так, попробуйте позже» и кнопка «Повторить».
3. Нажатие «Повторить»: снова Start, затем обычный таймлайн.

Сейчас контроллер кладёт в `AsyncError` в основном `Failure.unexpected`, поэтому на splash почти всегда будет этот `displayMessage`. Запасная строка нужна на случай сырого объекта.
