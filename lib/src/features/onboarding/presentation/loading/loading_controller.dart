import 'dart:async';

import 'package:flutter_echat/src/features/onboarding/data/repositories/onboarding_repository_provider.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_timings.dart';
import 'package:flutter_echat/src/utils/router/app_routes.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'loading_state.dart';

part 'loading_controller.g.dart';

/// Контроллер экрана Loading (холодный старт).
///
/// Читает версию приложения и флаг онбординга через repository, затем по
/// [LoadingTimings] последовательно продвигает [LoadingPhase]
/// (start → middle → done) и выставляет [LoadingState.destination]
/// (Introduce или Login). Навигацию выполняет smart по
/// [LoadingState.readyToNavigate].
@riverpod
class LoadingController extends _$LoadingController {
  /// Fallback подписи версии, если [PackageInfo] недоступен.
  static const _versionFallback = '—';

  @override
  FutureOr<LoadingState> build() async {
    final version = await _readAppVersion();
    final isOnboardingSeen = await ref
        .read(onboardingRepositoryProvider)
        .isOnboardingSeen();

    unawaited(_runTimeline(isOnboardingSeen));

    return LoadingState.initial(version: version)
        .copyWith(onboardingSeen: isOnboardingSeen);
  }

  /// Marketing version из pubspec; при ошибке — [_versionFallback] (splash не падает).
  Future<String> _readAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final version = packageInfo.version.trim();
      return version.isEmpty ? _versionFallback : version;
    } on Object {
      return _versionFallback;
    }
  }

  /// Последовательно продвигает фазы splash и выставляет destination.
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
        destination:
            isOnboardingSeen ? AppRoute.login : AppRoute.introduce,
      ),
    );
  }
}
