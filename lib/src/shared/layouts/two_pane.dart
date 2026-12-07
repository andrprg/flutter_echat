import 'dart:math' as math;

import 'package:flutter_echat/src/utils/constants/sizes.dart';
import 'package:material_ui/material_ui.dart';

/// Master–detail раскладка в две колонки: фиксированный [master] + гибкий [detail].
///
/// Dumb-обёртка для tablet/desktop (chats / groups shell). Не знает о breakpoints —
/// когда показывать [TwoPane] вместо phone-stack, решает smart-shell.
///
/// Типичные значения ширин (передаёт smart-shell):
/// — tablet (по умолчанию): [TSizes.masterPaneWidthTablet],
///   clamp [TSizes.masterMinWidthTablet]–[TSizes.masterMaxWidthTablet],
///   [minDetailWidth] = [TSizes.minDetailWidthTablet];
/// — desktop: [TSizes.masterPaneWidthDesktop],
///   clamp [TSizes.masterMinWidthDesktop]–[TSizes.masterMaxWidthDesktop],
///   [minDetailWidth] = [TSizes.minDetailWidthDesktop].
///
/// См. также [docs/layouts-tablet-desktop.md] §4.1.
class TwoPane extends StatelessWidget {
  const TwoPane({
    super.key,
    required this.master,
    required this.detail,
    this.masterWidth = TSizes.masterPaneWidthTablet,
    this.masterMinWidth = TSizes.masterMinWidthTablet,
    this.masterMaxWidth = TSizes.masterMaxWidthTablet,
    this.minDetailWidth = TSizes.minDetailWidthTablet,
  });

  /// Левая колонка (список чатов / групп).
  final Widget master;

  /// Правая колонка (переписка или empty placeholder).
  final Widget detail;

  /// Ширина master-колонки в логических пикселях.
  final double masterWidth;
  final double masterMinWidth;
  final double masterMaxWidth;
  final double minDetailWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;

        // 1) Коридор из дока: 300 → [280, 340]
        var width = masterWidth.clamp(masterMinWidth, masterMaxWidth);

        // 2) Оставить место под detail, если возможно
        final maxForMaster = math.max(0.0, available - minDetailWidth);
        if (width > maxForMaster) {
          width = maxForMaster;
        }

        // 3) Не уходить ниже min, пока экран вообще позволяет;
        //    если available < masterMin — берём available (нет overflow)
        width = width.clamp(0.0, available);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: width, child: master),
            Expanded(child: detail),
          ],
        );
      },
    );
  }
}
