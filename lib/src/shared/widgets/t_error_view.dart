import 'package:flutter_echat/src/shared/widgets/t_button_widget.dart';
import 'package:flutter_echat/src/utils/constants/colors.dart';
import 'package:flutter_echat/src/utils/constants/sizes.dart';
import 'package:flutter_echat/src/utils/helpers/helper_functions.dart';
import 'package:material_ui/material_ui.dart';

/// Ошибка загрузки экрана: текст и повтор на месте контента.
///
/// Dumb-виджет: только [message] + [onRetry], без Riverpod и `Failure`.
/// Текст уже готов — smart передаёт `Failure.displayMessage`.
///
/// Не путать с [TErrorBannerWidget]: баннер — ошибка действия поверх экрана.
/// Этот виджет занимает место контента, когда экран не загрузился.
///
/// Пример:
/// ```dart
/// TErrorView(
///   message: failure.displayMessage,
///   onRetry: () => ref.invalidate(loadingControllerProvider),
/// )
/// ```
class TErrorView extends StatelessWidget {
  const TErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.retryLabel = 'Повторить',
  });

  /// Текст ошибки (`Failure.displayMessage`).
  final String message;

  /// Повтор загрузки: хост вызывает `ref.invalidate(...)`.
  final VoidCallback onRetry;

  /// Подпись кнопки повтора.
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = THelperFunctions.isDarkMode(context);
    final textColor = isDark ? TColors.white : TColors.neutral900;
    final iconColor = isDark ? TColors.error400 : TColors.error500;
    final iconBackground = isDark ? TColors.error50Dark : TColors.error50;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: TSizes.maxFormWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Icon(
                    Icons.error_outline,
                    color: iconColor,
                    size: 32,
                  ),
                ),
              ),
              gapH16,
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: textColor,
                    ),
              ),
              gapH24,
              TButtonWidget(
                label: retryLabel,
                onTap: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
