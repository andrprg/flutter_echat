import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_state.dart';
import 'package:flutter_echat/src/shared/widgets/t_logo.dart';
import 'package:flutter_echat/src/utils/constants/asset_package.dart';
import 'package:flutter_echat/src/utils/constants/colors.dart';
import 'package:flutter_echat/src/utils/constants/image_strings.dart';
import 'package:flutter_echat/src/utils/helpers/helper_functions.dart';
import 'package:flutter_echat/src/utils/theme/widget_themes/text_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// Вид загрузки приложения
class LoadingView extends StatelessWidget {
  const LoadingView({
    super.key,
    required this.phase,
    required this.version,
    required this.widthLogo,
    required this.widthLogoEchat,
    required this.widthSlogan,
  });

  final LoadingPhase phase;
  final String version;
  final double widthLogo;
  final double widthLogoEchat;
  final double widthSlogan;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    final revealed = phase == LoadingPhase.middle;
    const duration = Duration(milliseconds: 350);
    // Знак Start/Middle — общий TLogo.mark (тема, packageName, errorBuilder).
    Widget mark() => TLogo(variant: TLogoVariant.mark, width: widthLogo);

    if (phase != LoadingPhase.done) {
      return Center(child: _buildLogo(revealed, duration, mark, isDarkMode));
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 60, bottom: 45),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// Логотип Echat
            TLogo(variant: TLogoVariant.full, width: widthLogoEchat),
      
            /// Слоган
            VectorGraphic(
              loader: AssetBytesLoader(
                isDarkMode ? TImages.sloganBubbleDark : TImages.sloganBubbleLight,
                packageName: kEchatAssetPackage.isEmpty
                    ? null
                    : kEchatAssetPackage,
              ),
              width: widthSlogan,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.broken_image_outlined,
                  size: widthSlogan,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                );
              },
            ),
      
            /// Версия
            Text(
              'Версия $version',
              style: isDarkMode
                  ? TTextTheme.lightTextTheme.titleLarge?.copyWith(
                      color: TColors.lightBlue500,
                      fontWeight: FontWeight.w500,
                    )
                  : TTextTheme.darkTextTheme.titleLarge?.copyWith(
                      color: TColors.blue500,
                      fontWeight: FontWeight.w500,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// Логотип с анимацией
  AnimatedScale _buildLogo(
    bool revealed,
    Duration duration,
    Widget Function() mark,
    bool isDarkMode,
  ) {
    // Start: частичный grayscale как в design_kimi; Middle: исходные цвета.
    final grayscale = revealed ? 0.0 : (isDarkMode ? 0.4 : 0.35);

    return AnimatedScale(
      scale: revealed ? 1 : 0.96,
      duration: duration,
      curve: Curves.ease,
      child: AnimatedOpacity(
        opacity: revealed ? 1 : 0.38,
        duration: duration,
        curve: Curves.ease,
        child: ColorFiltered(
          colorFilter: _partialGrayscale(grayscale),
          child: mark(),
        ),
      ),
    );
  }
}

/// Частичное обесцвечивание как в design_kimi: доля [amount] пути к серому.
///
/// `0` — исходный цвет, `1` — полное обесцвечивание.
/// Светлая тема Start: `0.35`, тёмная: `0.4`.
ColorFilter _partialGrayscale(double amount) {
  const rw = 0.2126;
  const gw = 0.7152;
  const bw = 0.0722;
  final inv = 1 - amount;
  return ColorFilter.matrix(<double>[
    inv + amount * rw,
    amount * gw,
    amount * bw,
    0,
    0,
    amount * rw,
    inv + amount * gw,
    amount * bw,
    0,
    0,
    amount * rw,
    amount * gw,
    inv + amount * bw,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ]);
}
