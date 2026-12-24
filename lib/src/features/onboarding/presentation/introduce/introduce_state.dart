import 'package:flutter_echat/src/features/onboarding/presentation/introduce/introduce_steps.dart';
import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'introduce_state.freezed.dart';

/// Состояние экрана Introduce.
///
/// Индекс слайда, статус и ошибка записи `onboardingSeen`,
/// флаг успешного завершения. Когда [completed], smart уходит
/// на Login ([readyToNavigate]).
@freezed
abstract class IntroduceState with _$IntroduceState {
  const IntroduceState._();
  const factory IntroduceState({
    /// Индекс текущего слайда: от `0` до [IntroduceSteps.lastIndex].
    required int pageIndex,

    /// Идёт запись onboardingSeen в prefs?
    /// `true` — идёт запись, `false` — не идёт.
    required bool isCompleting,

    /// Ошибка записи `onboardingSeen` в prefs.
    ///
    /// `null` — ошибки нет. Появляется после неудачного завершения
    /// онбординга; в UI уходит только [Failure.displayMessage].
    Failure? error,

    /// Запись `onboardingSeen` прошла успешно.
    ///
    /// Smart после этого уходит на `/login`.
    required bool completed,
  }) = _IntroduceState;

  factory IntroduceState.initial() =>
      const IntroduceState(pageIndex: 0, isCompleting: false, completed: false);

  /// Последний слайд?
  bool get isLastPage => pageIndex == IntroduceSteps.lastIndex;

  /// `true`, когда запись флага удалась — smart уходит на `/login`.
  bool get readyToNavigate => completed;
}
