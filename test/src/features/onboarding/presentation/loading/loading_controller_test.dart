import 'dart:async';

import 'package:flutter_echat/src/features/onboarding/data/repositories/onboarding_repository_provider.dart';
import 'package:flutter_echat/src/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_controller.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_state.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_timings.dart';
import 'package:flutter_echat/src/utils/device/version_provider.dart';
import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:flutter_echat/src/utils/router/app_routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LoadingController.build', () {
    test(
      'после чтения — Start, версия, флаг онбординга, без destination',
      () async {
        final repo = _FakeOnboardingRepository(seen: false);
        final container = _container(repo);
        _keepAlive(container);

        final state = await container.read(loadingControllerProvider.future);

        expect(state.phase, LoadingPhase.start);
        expect(state.version, '1.2.3');
        expect(state.onboardingSeen, isFalse);
        expect(state.destination, isNull);
        expect(state.readyToNavigate, isFalse);
        expect(repo.isOnboardingSeenCalls, 1);
      },
    );

    test(
      'пока versionProvider грузится, контроллер остаётся в AsyncLoading',
      () async {
        final container = _container(
          _FakeOnboardingRepository(),
          version: const AsyncLoading(),
        );
        _keepAlive(container);

        await Future<void>.delayed(Duration.zero);

        final asyncState = container.read(loadingControllerProvider);
        expect(asyncState.isLoading, isTrue);
        expect(asyncState.hasValue, isFalse);
      },
    );

    test('ждёт versionProvider и записывает готовую версию', () async {
      final version = Completer<String>();
      final container = ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            _FakeOnboardingRepository(),
          ),
          versionProvider.overrideWith((ref) => version.future),
        ],
      );
      _keepAlive(container);

      final pending = container.read(loadingControllerProvider.future);
      expect(container.read(loadingControllerProvider).isLoading, isTrue);

      version.complete('9.9.9');
      final state = await pending;

      expect(state.phase, LoadingPhase.start);
      expect(state.version, '9.9.9');
    });

    test('сбой versionProvider даёт unknownVersion', () async {
      final container = _container(
        _FakeOnboardingRepository(),
        version: AsyncError(StateError('нет версии'), StackTrace.empty),
      );
      _keepAlive(container);

      final state = await container.read(loadingControllerProvider.future);

      expect(state.phase, LoadingPhase.start);
      expect(state.version, LoadingState.unknownVersion);
      expect(state.onboardingSeen, isFalse);
    });

    test('онбординг уже видели — флаг true в начальном снимке', () async {
      final container = _container(_FakeOnboardingRepository(seen: true));
      _keepAlive(container);

      final state = await container.read(loadingControllerProvider.future);

      expect(state.onboardingSeen, isTrue);
      expect(state.destination, isNull);
    });

    test(
      'Failure из repository попадает в AsyncError без повторной обёртки',
      () async {
        const failure = Failure.network('нет сети');
        final container = _container(_FakeOnboardingRepository(error: failure));
        _keepAlive(container);

        await expectLater(
          container.read(loadingControllerProvider.future),
          throwsA(failure),
        );

        final asyncState = container.read(loadingControllerProvider);
        expect(asyncState.hasError, isTrue);
        expect(asyncState.error, failure);
      },
    );

    test(
      'произвольная ошибка repository оборачивается в Failure.unexpected',
      () async {
        final error = StateError('prefs недоступны');
        final container = _container(_FakeOnboardingRepository(error: error));
        _keepAlive(container);

        await expectLater(
          container.read(loadingControllerProvider.future),
          throwsA(
            isA<UnexpectedFailure>().having(
              (failure) => failure.error,
              'error',
              same(error),
            ),
          ),
        );

        final asyncState = container.read(loadingControllerProvider);
        expect(asyncState.error, isA<UnexpectedFailure>());
        expect((asyncState.error! as UnexpectedFailure).error, same(error));
      },
    );
  });

  group('LoadingController timeline', () {
    test('последовательно Start → Middle → Done, затем destination', () async {
      final container = _container(_FakeOnboardingRepository(seen: false));
      _keepAlive(container);

      final initial = await container.read(loadingControllerProvider.future);
      expect(initial.phase, LoadingPhase.start);
      expect(initial.destination, isNull);

      final middle = await _waitFor(
        container,
        (state) => state.phase == LoadingPhase.middle,
      );
      expect(middle.destination, isNull);
      expect(middle.readyToNavigate, isFalse);

      final done = await _waitFor(
        container,
        (state) => state.phase == LoadingPhase.done,
      );
      expect(done.destination, isNull);
      expect(done.readyToNavigate, isFalse);

      final ready = await _waitFor(container, (state) => state.readyToNavigate);
      expect(ready.phase, LoadingPhase.done);
      expect(ready.destination, AppRoute.introduce);
      expect(ready.version, '1.2.3');
      expect(ready.onboardingSeen, isFalse);
    });

    test('онбординг не видели — destination Introduce', () async {
      final container = _container(_FakeOnboardingRepository(seen: false));
      _keepAlive(container);

      await container.read(loadingControllerProvider.future);
      final ready = await _waitFor(container, (state) => state.readyToNavigate);

      expect(ready.destination, AppRoute.introduce);
    });

    test('онбординг видели — destination Login', () async {
      final container = _container(_FakeOnboardingRepository(seen: true));
      _keepAlive(container);

      await container.read(loadingControllerProvider.future);
      final ready = await _waitFor(container, (state) => state.readyToNavigate);

      expect(ready.destination, AppRoute.login);
      expect(ready.onboardingSeen, isTrue);
    });

    test('invalidate перезапускает splash с фазы Start', () async {
      final repo = _FakeOnboardingRepository(seen: false);
      final container = _container(repo);
      _keepAlive(container);

      await container.read(loadingControllerProvider.future);
      await _waitFor(container, (state) => state.readyToNavigate);
      expect(repo.isOnboardingSeenCalls, 1);

      container.invalidate(loadingControllerProvider);
      final restarted = await container.read(loadingControllerProvider.future);

      expect(restarted.phase, LoadingPhase.start);
      expect(restarted.destination, isNull);
      expect(restarted.readyToNavigate, isFalse);
      expect(repo.isOnboardingSeenCalls, 2);

      final readyAgain = await _waitFor(
        container,
        (state) => state.readyToNavigate,
      );
      expect(readyAgain.destination, AppRoute.introduce);
    });

    test('dispose во время таймлайна не роняет зону', () async {
      final container = _container(_FakeOnboardingRepository());
      final sub = container.listen(
        loadingControllerProvider,
        (_, _) {},
        onError: (_, _) {},
      );
      await container.read(loadingControllerProvider.future);

      sub.close();
      container.dispose();

      await Future<void>.delayed(_fullTimeline + _timelineSlack);
    });
  });
}

const _timelineSlack = Duration(milliseconds: 80);

Duration get _fullTimeline =>
    LoadingTimings.startToMiddle +
    LoadingTimings.middleToDone +
    LoadingTimings.doneHold;

ProviderContainer _container(
  OnboardingRepository repository, {
  AsyncValue<String> version = const AsyncData('1.2.3'),
}) {
  return ProviderContainer.test(
    retry: (_, _) => null,
    overrides: [
      onboardingRepositoryProvider.overrideWithValue(repository),
      versionProvider.overrideWithValue(version),
    ],
  );
}

/// Держит autoDispose-провайдер живым на время теста.
void _keepAlive(ProviderContainer container) {
  final sub = container.listen(
    loadingControllerProvider,
    (_, _) {},
    onError: (_, _) {},
  );
  addTearDown(sub.close);
}

/// Ждёт снимок [LoadingState], удовлетворяющий [predicate].
Future<LoadingState> _waitFor(
  ProviderContainer container,
  bool Function(LoadingState state) predicate, {
  Duration timeout = const Duration(seconds: 5),
}) {
  final current = container.read(loadingControllerProvider).value;
  if (current != null && predicate(current)) {
    return Future<LoadingState>.value(current);
  }

  final completer = Completer<LoadingState>();
  late final ProviderSubscription<AsyncValue<LoadingState>> sub;
  sub = container.listen(loadingControllerProvider, (previous, next) {
    final value = next.value;
    if (value != null && predicate(value) && !completer.isCompleted) {
      completer.complete(value);
    }
  }, onError: (_, _) {});

  return completer.future.timeout(timeout).whenComplete(sub.close);
}

/// Фейковый [OnboardingRepository] для unit-тестов контроллера.
class _FakeOnboardingRepository implements OnboardingRepository {
  _FakeOnboardingRepository({this.seen = false, this.error});

  final bool seen;
  final Object? error;
  int isOnboardingSeenCalls = 0;

  @override
  Future<bool> isOnboardingSeen() async {
    isOnboardingSeenCalls += 1;
    final thrown = error;
    if (thrown != null) {
      throw thrown;
    }
    return seen;
  }

  @override
  Future<Either<Failure, Unit>> setOnboardingSeen() async => right(unit);
}
