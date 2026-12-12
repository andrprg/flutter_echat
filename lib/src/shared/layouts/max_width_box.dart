import 'package:flutter_echat/src/utils/constants/sizes.dart';
import 'package:material_ui/material_ui.dart';

/// Ограничивает ширину [child] и центрирует его по горизонтали.
///
/// Для одноколоночных экранов на tablet/desktop (auth, profile, more).
/// На ширине меньше [maxWidth] занимает всю доступную ширину родителя.
///
/// Типичные значения [maxWidth]:
/// — [TSizes.maxOnboardingWidth] (440) — Introduce на tablet / desktop;
/// — [TSizes.maxFormWidth] (480) — формы входа / регистрации;
/// — [TSizes.maxContentWidth] (720) — profile / more (по умолчанию).
class MaxWidthBox extends StatelessWidget {
  const MaxWidthBox({
    super.key,
    required this.child,
    this.maxWidth = TSizes.maxContentWidth,
    this.alignment = Alignment.topCenter,
  });

  /// Контент одноколоночного экрана.
  final Widget child;

  /// Максимальная ширина колонки.
  final double maxWidth;

  /// Выравнивание колонки в доступном пространстве.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(
          width: double.infinity,
          child: child,
        ),
      ),
    );
  }
}
