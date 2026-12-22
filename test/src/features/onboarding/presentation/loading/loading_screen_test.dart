import 'dart:async';

import 'package:flutter_echat/src/features/onboarding/data/repositories/onboarding_repository_provider.dart';
import 'package:flutter_echat/src/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_controller.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_screen.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_state.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_timings.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_view.dart';
import 'package:flutter_echat/src/shared/widgets/t_error_view.dart';
import 'package:flutter_echat/src/utils/constants/breakpoints.dart';
import 'package:flutter_echat/src/utils/device/version_provider.dart';
import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:flutter_echat/src/utils/providers/app_breakpoint_provider.dart';
import 'package:flutter_echat/src/utils/router/app_routes.dart';
import 'package:flutter_echat/src/utils/theme/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<GoRouter> pumpScreen(
    WidgetTester tester, {
    required OnboardingRepository repository,
    AppBreakpoint breakpoint = AppBreakpoint.phone,
  }) async {
    final router = GoRouter(
      initialLocation: '/loading',
      routes: [
        GoRoute(
          path: '/loading',
          name: AppRoute.loading.name,
          builder: (_, _) => const LoadingScreen(),
        ),
        GoRoute(
          path: '/introduce',
          name: AppRoute.introduce.name,
          builder: (_, _) => const Text('introduce-page'),
        ),
        GoRoute(
          path: '/login',
          name: AppRoute.login.name,
          builder: (_, _) => const Text('login-page'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(repository),
          appBreakpointProvider.overrideWithValue(breakpoint),
          versionProvider.overrideWithValue(const AsyncData('1.2.3')),
        ],
        child: MaterialApp.router(
          theme: TAppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );

    return router;
  }

  LoadingView loadingViewOf(WidgetTester tester) {
    return tester.widget<LoadingView>(find.byType(LoadingView));
  }

  /// Прокручивает splash-таймлайн и кадр навигации.
  ///
  /// Таймеры [Future.delayed] в контроллере не отменяются при dispose,
  /// поэтому их нужно доиграть до конца теста.
  /// После [LoadingTimings.doneHold] нужен ещё кадр: `goNamed` ставится
  /// в `addPostFrameCallback`.
  Future<void> pumpTimeline(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    await tester.pump(LoadingTimings.startToMiddle);
    await tester.pump();
    await tester.pump(LoadingTimings.middleToDone);
    await tester.pump();
    await tester.pump(LoadingTimings.doneHold);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('на загрузке сразу кадр Start и версия «—»', (tester) async {
    final hold = Completer<bool>();
    await pumpScreen(tester, repository: _FakeOnboardingRepository(hold: hold));

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(LoadingView), findsOneWidget);
    expect(loadingViewOf(tester).phase, LoadingPhase.start);
    expect(loadingViewOf(tester).version, LoadingState.unknownVersion);
    expect(find.byType(TErrorView), findsNothing);

    hold.complete(false);
    await pumpTimeline(tester);
  });

  testWidgets('после чтения показывает версию из versionProvider', (
    tester,
  ) async {
    await pumpScreen(tester, repository: _FakeOnboardingRepository());
    await tester.pump();

    expect(loadingViewOf(tester).phase, LoadingPhase.start);
    expect(loadingViewOf(tester).version, '1.2.3');

    await pumpTimeline(tester);
  });

  testWidgets('phone передаёт узкие размеры логотипа', (tester) async {
    await pumpScreen(
      tester,
      repository: _FakeOnboardingRepository(),
      breakpoint: AppBreakpoint.phone,
    );

    expect(loadingViewOf(tester).widthLogo, 88);
    expect(loadingViewOf(tester).widthLogoEchat, 118);
    expect(loadingViewOf(tester).widthSlogan, 300);

    await pumpTimeline(tester);
  });

  testWidgets('tablet передаёт широкие размеры логотипа', (tester) async {
    await pumpScreen(
      tester,
      repository: _FakeOnboardingRepository(),
      breakpoint: AppBreakpoint.tablet,
    );

    expect(loadingViewOf(tester).widthLogo, 120);
    expect(loadingViewOf(tester).widthLogoEchat, 141);
    expect(loadingViewOf(tester).widthSlogan, 340);

    await pumpTimeline(tester);
  });

  testWidgets('Failure показывает TErrorView с displayMessage', (tester) async {
    const failure = Failure.network();
    await pumpScreen(
      tester,
      repository: _FakeOnboardingRepository(error: failure),
    );
    await tester.pump();

    expect(find.byType(TErrorView), findsOneWidget);
    expect(find.text(failure.displayMessage), findsOneWidget);
    expect(find.byType(LoadingView), findsNothing);
  });

  testWidgets('сырая ошибка показывает unexpected displayMessage', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      repository: _FakeOnboardingRepository(error: StateError('prefs')),
    );
    await tester.pump();

    expect(find.byType(TErrorView), findsOneWidget);
    expect(
      find.text(const Failure.unexpected('x').displayMessage),
      findsOneWidget,
    );
  });

  testWidgets('Повторить перезапускает загрузку после ошибки', (tester) async {
    final repo = _FakeOnboardingRepository(error: const Failure.network());
    await pumpScreen(tester, repository: repo);
    await tester.pump();
    expect(find.byType(TErrorView), findsOneWidget);

    repo.error = null;
    await tester.tap(find.text('Повторить'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(TErrorView), findsNothing);
    expect(find.byType(LoadingView), findsOneWidget);
    expect(repo.isOnboardingSeenCalls, 2);

    await pumpTimeline(tester);
  });

  testWidgets('онбординг не видели — после Done уходит на Introduce', (
    tester,
  ) async {
    final router = await pumpScreen(
      tester,
      repository: _FakeOnboardingRepository(seen: false),
    );
    await pumpTimeline(tester);

    expect(find.text('introduce-page'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/introduce');
  });

  testWidgets('онбординг видели — после Done уходит на Login', (tester) async {
    final router = await pumpScreen(
      tester,
      repository: _FakeOnboardingRepository(seen: true),
    );
    await pumpTimeline(tester);

    expect(find.text('login-page'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/login');
  });

  testWidgets('если destination уже готов, подписка сразу уводит со splash', (
    tester,
  ) async {
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        onboardingRepositoryProvider.overrideWithValue(
          _FakeOnboardingRepository(seen: false),
        ),
        appBreakpointProvider.overrideWithValue(AppBreakpoint.phone),
        versionProvider.overrideWithValue(const AsyncData('1.2.3')),
      ],
    );
    addTearDown(container.dispose);

    final keepAlive = container.listen(loadingControllerProvider, (_, _) {});
    addTearDown(keepAlive.close);

    // Таймеры контроллера в testWidgets живут в fake async — двигаем их pump.
    final pending = container.read(loadingControllerProvider.future);
    await tester.pump();
    await pending;
    await tester.pump(LoadingTimings.startToMiddle);
    await tester.pump();
    await tester.pump(LoadingTimings.middleToDone);
    await tester.pump();
    await tester.pump(LoadingTimings.doneHold);
    await tester.pump();
    expect(
      container.read(loadingControllerProvider).value?.readyToNavigate,
      isTrue,
    );

    final router = GoRouter(
      initialLocation: '/loading',
      routes: [
        GoRoute(
          path: '/loading',
          name: AppRoute.loading.name,
          builder: (_, _) => const LoadingScreen(),
        ),
        GoRoute(
          path: '/introduce',
          name: AppRoute.introduce.name,
          builder: (_, _) => const Text('introduce-page'),
        ),
        GoRoute(
          path: '/login',
          name: AppRoute.login.name,
          builder: (_, _) => const Text('login-page'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: TAppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('introduce-page'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/introduce');
  });
}

/// Фейковый [OnboardingRepository] для widget-тестов LoadingScreen.
class _FakeOnboardingRepository implements OnboardingRepository {
  _FakeOnboardingRepository({this.seen = false, this.error, this.hold});

  final bool seen;
  Object? error;
  final Completer<bool>? hold;
  int isOnboardingSeenCalls = 0;

  @override
  Future<bool> isOnboardingSeen() async {
    isOnboardingSeenCalls += 1;
    final pending = hold;
    if (pending != null) {
      return pending.future;
    }
    final thrown = error;
    if (thrown != null) {
      throw thrown;
    }
    return seen;
  }

  @override
  Future<Either<Failure, Unit>> setOnboardingSeen() async => right(unit);
}
