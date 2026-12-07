import 'package:material_ui/material_ui.dart';
import 'package:flutter_echat/src/shared/widgets/t_logo.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Mark', type: TLogo)
Widget buildTLogoMark(BuildContext context) {
  return const Center(
    child: TLogo(
      variant: TLogoVariant.mark,
      width: 48,
      height: 48,
    ),
  );
}

@widgetbook.UseCase(name: 'Full', type: TLogo)
Widget buildTLogoFull(BuildContext context) {
  return const Center(
    child: TLogo(
      variant: TLogoVariant.full,
      height: 40,
    ),
  );
}
