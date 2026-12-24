import 'package:flutter_echat/src/features/onboarding/presentation/introduce/widgets/t_introduce_page_indicator.dart';
import 'package:flutter_echat/src/utils/constants/colors.dart';
import 'package:flutter_echat/src/utils/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpIndicator(
    WidgetTester tester, {
    required int count,
    required int index,
    Brightness brightness = Brightness.light,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: brightness == Brightness.dark
            ? TAppTheme.darkTheme
            : TAppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: TIntroducePageIndicator(count: count, index: index),
          ),
        ),
      ),
    );
  }

  List<AnimatedContainer> containersOf(WidgetTester tester) {
    return tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .toList();
  }

  List<BoxDecoration> decorationsOf(WidgetTester tester) {
    return containersOf(tester)
        .map((container) => container.decoration! as BoxDecoration)
        .toList();
  }

  List<double?> widthsOf(WidgetTester tester) {
    return containersOf(tester)
        .map((container) => container.constraints?.maxWidth)
        .toList();
  }

  testWidgets('рисует count точек, активная шире остальных', (tester) async {
    await pumpIndicator(tester, count: 3, index: 1);
    await tester.pumpAndSettle();

    expect(containersOf(tester), hasLength(3));
    expect(widthsOf(tester), [8, 26, 8]);

    final decorations = decorationsOf(tester);
    expect(decorations[0].color, TColors.neutral100);
    expect(decorations[0].gradient, isNull);
    expect(decorations[1].color, isNull);
    expect(decorations[1].gradient, TColors.gradientLightBlue);
    expect(decorations[2].color, TColors.neutral100);
    expect(decorations[2].gradient, isNull);
  });

  testWidgets('на первой странице активна первая точка', (tester) async {
    await pumpIndicator(tester, count: 3, index: 0);
    await tester.pumpAndSettle();

    expect(widthsOf(tester), [26, 8, 8]);

    final decorations = decorationsOf(tester);
    expect(decorations[0].gradient, TColors.gradientLightBlue);
    expect(decorations[1].color, TColors.neutral100);
    expect(decorations[2].color, TColors.neutral100);
  });

  testWidgets('на последней странице активна последняя точка', (tester) async {
    await pumpIndicator(tester, count: 3, index: 2);
    await tester.pumpAndSettle();

    expect(widthsOf(tester), [8, 8, 26]);

    final decorations = decorationsOf(tester);
    expect(decorations[0].color, TColors.neutral100);
    expect(decorations[1].color, TColors.neutral100);
    expect(decorations[2].gradient, TColors.gradientLightBlue);
  });

  testWidgets('в тёмной теме неактивные точки — outline dark', (tester) async {
    await pumpIndicator(
      tester,
      count: 3,
      index: 1,
      brightness: Brightness.dark,
    );
    await tester.pumpAndSettle();

    final decorations = decorationsOf(tester);
    expect(decorations[0].color, TColors.neutral700);
    expect(decorations[1].gradient, TColors.gradientLightBlue);
    expect(decorations[2].color, TColors.neutral700);
  });

  test('assert: count должен быть больше 0', () {
    expect(
      () => TIntroducePageIndicator(count: 0, index: 0),
      throwsAssertionError,
    );
  });

  test('assert: index должен быть в диапазоне 0..count-1', () {
    expect(
      () => TIntroducePageIndicator(count: 3, index: -1),
      throwsAssertionError,
    );
    expect(
      () => TIntroducePageIndicator(count: 3, index: 3),
      throwsAssertionError,
    );
  });
}
