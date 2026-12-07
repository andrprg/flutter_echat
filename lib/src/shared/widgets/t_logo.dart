import 'package:flutter_echat/src/utils/constants/asset_package.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// Вариант логотипа E-Chat.
enum TLogoVariant {
  /// Только знак (`logo_light` / `logo_dark`).
  mark,

  /// Знак + wordmark (`logo_echat_light` / `logo_echat_dark`).
  full,
}

/// Логотип приложения из SVG в `assets/logos/`.
///
/// Dumb-виджет: light/dark выбирается по [ThemeData.brightness].
/// Рендер через [VectorGraphic] (как [TIconWidget]); цвета SVG без color filter.
class TLogo extends StatelessWidget {
  const TLogo({
    super.key,
    this.variant = TLogoVariant.mark,
    this.width,
    this.height,
  });

  /// Знак или знак + «E-Chat».
  final TLogoVariant variant;

  /// Ширина; если null — Intrinsic по SVG / [height].
  final double? width;

  /// Высота; если null — Intrinsic по SVG / [width].
  final double? height;

  static BytesLoader _createLoader({
    required TLogoVariant variant,
    required bool isDark,
  }) {
    final suffix = isDark ? 'dark' : 'light';
    final name = switch (variant) {
      TLogoVariant.mark => 'logo_$suffix.svg',
      TLogoVariant.full => 'logo_echat_$suffix.svg',
    };
    return AssetBytesLoader(
      'assets/logos/$name',
      packageName: kEchatAssetPackage.isEmpty ? null : kEchatAssetPackage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return VectorGraphic(
      loader: _createLoader(variant: variant, isDark: isDark),
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.broken_image_outlined,
          size: height ?? width ?? 24,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
      },
    );
  }
}
