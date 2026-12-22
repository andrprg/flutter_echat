import 'package:flutter_echat/src/utils/router/app_routes.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'loading_state.freezed.dart';

/// Фаза splash-анимации Loading (макеты Start → Middle → Done).
///
/// Контроллер продвигает фазы по таймеру; dumb-view рисует UI по текущей фазе.
enum LoadingPhase {
  /// Только знак логотипа, приглушённая яркость.
  start,

  /// Знак в полную яркость бренда.
  middle,

  /// Полный логотип (`TLogo.full`), слоган и версия; после неё — навигация.
  done,
}

/// UI-состояние экрана Loading (холодный старт).
///
/// Фаза анимации, версия и флаг онбординга. Когда задан [destination],
/// smart уходит на Introduce или Login ([readyToNavigate]).
///
/// Поля ошибки нет: если prefs не прочитались, datasource вернёт `false`,
/// и пользователь снова увидит Introduce — без баннера на splash.
@freezed
abstract class LoadingState with _$LoadingState {
  const LoadingState._();

  /// Неизвестная версия
  static const unknownVersion = '—';

  const factory LoadingState({
    /// Текущая фаза анимации Start → Middle → Done.
    required LoadingPhase phase,

    /// Строка версии для подписи внизу (из pubspec / константы).
    required String version,

    /// Онбординг уже видели?
    ///
    /// `null` — ещё не читали prefs. После чтения — `true` или `false`.
    /// Если чтение упало, будет `false` (как у нового пользователя).
    bool? onboardingSeen,

    /// Куда идти после Done: Introduce или Login.
    AppRoute? destination,
  }) = _LoadingState;

  /// Начальный снимок: фаза Start, prefs ещё не читали, маршрута нет.
  factory LoadingState.initial({required String version}) => LoadingState(
        phase: LoadingPhase.start,
        version: version,
      );

  /// `true`, когда маршрут выбран — smart может уходить.
  bool get readyToNavigate => destination != null;
}
