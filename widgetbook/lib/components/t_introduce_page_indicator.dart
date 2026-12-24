import 'package:flutter_echat/src/features/onboarding/presentation/introduce/widgets/t_introduce_page_indicator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Interactive', type: TIntroducePageIndicator)
Widget buildTIntroducePageIndicatorInteractive(BuildContext context) {
  final count = context.knobs.int.slider(
    label: 'count',
    initialValue: 3,
    min: 1,
    max: 8,
  );
  final rawIndex = context.knobs.int.slider(
    label: 'index',
    initialValue: 0,
    min: 0,
    max: 7,
  );
  final index = rawIndex.clamp(0, count - 1);

  return Center(
    child: TIntroducePageIndicator(count: count, index: index),
  );
}

@widgetbook.UseCase(name: 'First', type: TIntroducePageIndicator)
Widget buildTIntroducePageIndicatorFirst(BuildContext context) {
  return const Center(child: TIntroducePageIndicator(count: 3, index: 0));
}

@widgetbook.UseCase(name: 'Middle', type: TIntroducePageIndicator)
Widget buildTIntroducePageIndicatorMiddle(BuildContext context) {
  return const Center(child: TIntroducePageIndicator(count: 3, index: 1));
}

@widgetbook.UseCase(name: 'Last', type: TIntroducePageIndicator)
Widget buildTIntroducePageIndicatorLast(BuildContext context) {
  return const Center(child: TIntroducePageIndicator(count: 3, index: 2));
}
