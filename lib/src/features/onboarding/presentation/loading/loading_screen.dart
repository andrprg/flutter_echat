import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_controller.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_state.dart';
import 'package:flutter_echat/src/features/onboarding/presentation/loading/loading_view.dart';
import 'package:flutter_echat/src/shared/widgets/t_async_value_widget.dart';
import 'package:flutter_echat/src/shared/widgets/t_error_view.dart';
import 'package:flutter_echat/src/utils/constants/breakpoints.dart';
import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:flutter_echat/src/utils/providers/app_breakpoint_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LoadingScreen extends ConsumerWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakpoint = ref.watch(appBreakpointProvider);
    final asyncState = ref.watch(loadingControllerProvider);

    final isPhone = breakpoint == AppBreakpoint.phone;
    final widthLogo = isPhone ? 88.0 : 120.0;
    final widthLogoEchat = isPhone ? 118.0 : 141.0;
    final widthSlogan = isPhone ? 300.0 : 340.0;

    // ref.listen в build у ConsumerWidget вызывает callback только на следующее
    // изменение провайдера. В Riverpod 3 у этого listen нет fireImmediately:
    // подписка переживает rebuild, и немедленный вызов срабатывал бы на каждой
    // перерисовке. Поэтому текущий снимок проверяем сами: если экран открылся
    // или пересобрался уже с готовым destination, одного listen мало —
    // callback молчит, пока значение снова не изменится, и пользователь
    // остался бы на splash. Сам переход _goIfReady откладывает на кадр после
    // build: навигация во время сборки виджета недопустима.
    ref.listen(loadingControllerProvider, (previous, next) {
      _goIfReady(context, next);
    });
    _goIfReady(context, asyncState);

    return Scaffold(
      body: TAsyncValueWidget<LoadingState>(
        value: asyncState,
        data: (state) => LoadingView(
          phase: state.phase,
          version: state.version,
          widthLogo: widthLogo,
          widthLogoEchat: widthLogoEchat,
          widthSlogan: widthSlogan,
        ),
        loadingWidget: LoadingView(
          phase: LoadingPhase.start,
          version: LoadingState.unknownVersion,
          widthLogo: widthLogo,
          widthLogoEchat: widthLogoEchat,
          widthSlogan: widthSlogan,
        ),
        errorWidget: switch (asyncState.error) {
          final Failure failure => TErrorView(
            message: failure.displayMessage,
            onRetry: () => ref.invalidate(loadingControllerProvider),
          ),
          final Object error => TErrorView(
            message: Failure.unexpected(error).displayMessage,
            onRetry: () => ref.invalidate(loadingControllerProvider),
          ),
          null => null,
        },
      ),
    );
  }
}

/// Уводит на Introduce или Login, когда splash уже в Done и маршрут выбран.
///
/// Переход после кадра: listen и проверка текущего снимка выполняются в build.
void _goIfReady(BuildContext context, AsyncValue<LoadingState> asyncState) {
  final state = asyncState.value;
  if (state == null) return;

  final LoadingState(:phase, :readyToNavigate, :destination) = state;
  if (phase != LoadingPhase.done || !readyToNavigate || destination == null) {
    return;
  }

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    context.goNamed(destination.name);
  });
}
