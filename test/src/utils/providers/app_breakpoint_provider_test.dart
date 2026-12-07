import 'package:flutter_echat/src/utils/constants/breakpoints.dart';
import 'package:flutter_echat/src/utils/providers/app_breakpoint_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('primaryViewLogicalWidth', () {
    test('возвращает logical width implicit view', () {
      final binding = TestWidgetsFlutterBinding.instance;
      final view = binding.platformDispatcher.implicitView!;
      final expected = view.physicalSize.width / view.devicePixelRatio;

      expect(primaryViewLogicalWidth(binding), expected);
    });
  });

  group('appBreakpointProvider', () {
    test('читает breakpoint из текущего view', () {
      final binding = TestWidgetsFlutterBinding.instance;
      final width = primaryViewLogicalWidth(binding)!;
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        container.read(appBreakpointProvider),
        appBreakpointFromWidth(width),
      );
    });
  });

  group('ResponsiveBuilder', () {
    /// [ProviderScope] — прямой аргумент [WidgetTester.pumpWidget].
    /// Иначе lint считает scope вложенным и требует `dependencies`
    /// у не-scoped [appBreakpointProvider].
    Future<void> pumpResponsive(
      WidgetTester tester, {
      required AppBreakpoint breakpoint,
      WidgetBuilder? phone,
      WidgetBuilder? tablet,
      WidgetBuilder? desktop,
    }) {
      return tester.pumpWidget(
        ProviderScope(
          overrides: [
            appBreakpointProvider.overrideWithValue(breakpoint),
          ],
          child: MaterialApp(
            home: ResponsiveBuilder(
              phone: phone ?? (_) => const Text('phone'),
              tablet: tablet,
              desktop: desktop,
            ),
          ),
        ),
      );
    }

    testWidgets('phone → phone builder', (tester) async {
      await pumpResponsive(tester, breakpoint: AppBreakpoint.phone);
      expect(find.text('phone'), findsOneWidget);
    });

    testWidgets('tablet без tablet → phone', (tester) async {
      await pumpResponsive(tester, breakpoint: AppBreakpoint.tablet);
      expect(find.text('phone'), findsOneWidget);
    });

    testWidgets('tablet с tablet → tablet', (tester) async {
      await pumpResponsive(
        tester,
        breakpoint: AppBreakpoint.tablet,
        tablet: (_) => const Text('tablet'),
      );
      expect(find.text('tablet'), findsOneWidget);
      expect(find.text('phone'), findsNothing);
    });

    testWidgets('desktop без desktop/tablet → phone', (tester) async {
      await pumpResponsive(tester, breakpoint: AppBreakpoint.desktop);
      expect(find.text('phone'), findsOneWidget);
    });

    testWidgets('desktop без desktop → tablet', (tester) async {
      await pumpResponsive(
        tester,
        breakpoint: AppBreakpoint.desktop,
        tablet: (_) => const Text('tablet'),
      );
      expect(find.text('tablet'), findsOneWidget);
    });

    testWidgets('desktop с desktop → desktop', (tester) async {
      await pumpResponsive(
        tester,
        breakpoint: AppBreakpoint.desktop,
        tablet: (_) => const Text('tablet'),
        desktop: (_) => const Text('desktop'),
      );
      expect(find.text('desktop'), findsOneWidget);
      expect(find.text('tablet'), findsNothing);
    });

    testWidgets('неактивные builders не вызываются', (tester) async {
      var phoneCalls = 0;
      var tabletCalls = 0;
      var desktopCalls = 0;

      await pumpResponsive(
        tester,
        breakpoint: AppBreakpoint.phone,
        phone: (_) {
          phoneCalls++;
          return const Text('phone');
        },
        tablet: (_) {
          tabletCalls++;
          return const Text('tablet');
        },
        desktop: (_) {
          desktopCalls++;
          return const Text('desktop');
        },
      );

      expect(phoneCalls, 1);
      expect(tabletCalls, 0);
      expect(desktopCalls, 0);
    });
  });
}
