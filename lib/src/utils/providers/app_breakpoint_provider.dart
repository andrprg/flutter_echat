import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../constants/breakpoints.dart';

part 'app_breakpoint_provider.g.dart';

/// Logical width главного [FlutterView] (dp), без [BuildContext].
///
/// Берёт [PlatformDispatcher.implicitView], иначе первый из [views];
/// если view нет — `null` (тесты / ранний биндинг).
double? primaryViewLogicalWidth([WidgetsBinding? binding]) {
  final dispatcher = (binding ?? WidgetsBinding.instance).platformDispatcher;
  final view =
      dispatcher.implicitView ??
      (dispatcher.views.isEmpty ? null : dispatcher.views.first);
  if (view == null) return null;
  final dpr = view.devicePixelRatio;
  if (dpr == 0) return null;
  return view.physicalSize.width / dpr;
}

/// Публикует текущий [AppBreakpoint] по ширине окна.
///
/// Ширина — [primaryViewLogicalWidth] через [WidgetsBinding], без
/// [BuildContext]. Observer живёт на keepAlive-инстансе; [state]
/// меняется только если breakpoint реально сменился (клавиатура /
/// высота окна не дергают UI).
///
/// Smart-экраны читают этот провайдер; dumb-виджеты пороги не знают.
/// Имя провайдера сохранено: [appBreakpointProvider].
@Riverpod(keepAlive: true, name: 'appBreakpointProvider')
class AppBreakpointNotifier extends _$AppBreakpointNotifier {
  @override
  AppBreakpoint build() {
    final binding = WidgetsBinding.instance;
    final observer = _AppBreakpointMetricsObserver(_syncFromMetrics);
    binding.addObserver(observer);
    ref.onDispose(() => binding.removeObserver(observer));
    return _read();
  }

  void _syncFromMetrics() {
    final next = _read();
    if (next != state) state = next;
  }

  AppBreakpoint _read() {
    final width = primaryViewLogicalWidth();
    if (width == null) return AppBreakpoint.phone;
    return appBreakpointFromWidth(width);
  }
}

/// Слушает смену метрик окна и синхронизирует [appBreakpointProvider].
final class _AppBreakpointMetricsObserver with WidgetsBindingObserver {
  _AppBreakpointMetricsObserver(this._onMetricsChanged);

  final VoidCallback _onMetricsChanged;

  @override
  void didChangeMetrics() => _onMetricsChanged();
}

/// Smart-helper: выбирает child по [appBreakpointProvider].
///
/// Только для smart-слоя (`*_screen`, shell). В dumb (`*_view`, shared)
/// не использовать — там нет знания о breakpoints.
///
/// Children передаются как [WidgetBuilder], чтобы не создавать layout
/// неактивных веток заранее.
///
/// Fallback: `tablet ?? phone`, `desktop ?? tablet ?? phone`.
///
/// ```dart
/// ResponsiveBuilder(
///   phone: (_) => ChatListPhoneLayout(child: view),
///   tablet: (_) => ChatListTabletLayout(child: view),
///   desktop: (_) => ChatListDesktopLayout(child: view),
/// )
/// ```
class ResponsiveBuilder extends ConsumerWidget {
  const ResponsiveBuilder({
    super.key,
    required this.phone,
    this.tablet,
    this.desktop,
  });

  /// Layout для phone (`< 600`). Обязателен — базовый вариант.
  final WidgetBuilder phone;

  /// Layout для tablet (`600 … 1023`). Если `null` — используется [phone].
  final WidgetBuilder? tablet;

  /// Layout для desktop (`≥ 1024`). Если `null` — [tablet] или [phone].
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakpoint = ref.watch(appBreakpointProvider);
    final builder = switch (breakpoint) {
      AppBreakpoint.phone => phone,
      AppBreakpoint.tablet => tablet ?? phone,
      AppBreakpoint.desktop => desktop ?? tablet ?? phone,
    };
    return builder(context);
  }
}
