import 'dart:async';

import 'package:flutter_echat/src/features/onboarding/data/repositories/onboarding_repository_provider.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_timings.dart';
import 'package:flutter_echat/src/utils/device/version_provider.dart';
import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:flutter_echat/src/utils/router/app_routes.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'loading_state.dart';

part 'loading_controller.g.dart';

/// Контроллер экрана Loading (холодный старт).
///
/// [build] ждёт [versionProvider] (`future`); при сбое загрузки —
/// [LoadingState.unknownVersion]. Флаг онбординга читает через repository;
/// при сбое чтения repository возвращает `false`.
/// Затем возвращает [LoadingState.initial] с фазой Start, версией и флагом.
/// Таймлайн стартует после публикации этого снимка.
///
/// По [LoadingTimings] последовательно продвигает [LoadingPhase]
/// (start → middle → done), выдерживает [LoadingTimings.doneHold] и
/// выставляет [LoadingState.destination]: Login, если онбординг уже видели,
/// иначе Introduce. Навигацию выполняет smart по [LoadingState.readyToNavigate].
///
/// Прочий сбой [build] уходит в ошибку провайдера как [Failure].
@riverpod
class LoadingController extends _$LoadingController {
  @override
  FutureOr<LoadingState> build() async {
    try {
      final version = await _readVersion();
      final isOnboardingSeen = await ref
          .read(onboardingRepositoryProvider)
          .isOnboardingSeen();

      unawaited(Future<void>(() => _runTimeline(isOnboardingSeen)));

      return LoadingState.initial(version: version)
          .copyWith(onboardingSeen: isOnboardingSeen);
    } catch (error, stackTrace) {
      final failure = error is Failure ? error : Failure.unexpected(error);
      Error.throwWithStackTrace(failure, stackTrace);
    }
  }

  /// Ждёт [versionProvider] (`future`); при сбое — [LoadingState.unknownVersion].
  Future<String> _readVersion() async {
    try {
      return await ref.watch(versionProvider.future);
    } catch (_) {
      return LoadingState.unknownVersion;
    }
  }

  /// Продвигает фазы Start → Middle → Done, после [LoadingTimings.doneHold]
  /// выставляет destination.
  Future<void> _runTimeline(bool isOnboardingSeen) async {
    await _wait(LoadingTimings.startToMiddle);
    _setPhase(LoadingPhase.middle);

    await _wait(LoadingTimings.middleToDone);
    _setPhase(LoadingPhase.done);

    await _wait(LoadingTimings.doneHold);
    _setDestination(isOnboardingSeen);
  }

  Future<void> _wait(Duration duration) async {
    await Future<void>.delayed(duration);
  }

  void _setPhase(LoadingPhase phase) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(phase: phase));
  }

  void _setDestination(bool isOnboardingSeen) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;

    state = AsyncData(
      current.copyWith(
        destination: isOnboardingSeen ? AppRoute.login : AppRoute.introduce,
      ),
    );
  }
}
