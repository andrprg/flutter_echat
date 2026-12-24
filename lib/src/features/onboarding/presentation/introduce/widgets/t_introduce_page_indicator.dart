import 'package:flutter_echat/src/utils/constants/colors.dart';
import 'package:material_ui/material_ui.dart';

/// Индикатор текущей страницы onboarding: активная точка вытянута.
///
/// Dumb-виджет: [count] — число страниц, [index] — индекс текущей.
/// Неактивные точки берут [ColorScheme.outline] темы;
/// активная — [TColors.gradientLightBlue], как у primary-кнопки.
class TIntroducePageIndicator extends StatelessWidget {
  const TIntroducePageIndicator({
    super.key,
    required this.count,
    required this.index,
  }) : assert(count > 0, 'count должен быть больше 0'),
       assert(index >= 0 && index < count, 'index вне диапазона 0..count-1');

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final inactiveColor = Theme.of(context).colorScheme.outline;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 7),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            width: i == index ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == index ? null : inactiveColor,
              gradient: i == index ? TColors.gradientLightBlue : null,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ],
    );
  }
}
