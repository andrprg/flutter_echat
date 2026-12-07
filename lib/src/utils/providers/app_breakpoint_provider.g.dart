// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_breakpoint_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Публикует текущий [AppBreakpoint] по ширине окна.
///
/// Ширина — [primaryViewLogicalWidth] через [WidgetsBinding], без
/// [BuildContext]. Observer живёт на keepAlive-инстансе; [state]
/// меняется только если breakpoint реально сменился (клавиатура /
/// высота окна не дергают UI).
///
/// Smart-экраны читают этот провайдер; dumb-виджеты пороги не знают.
/// Имя провайдера сохранено: [appBreakpointProvider].

@ProviderFor(AppBreakpointNotifier)
final appBreakpointProvider = AppBreakpointNotifierProvider._();

/// Публикует текущий [AppBreakpoint] по ширине окна.
///
/// Ширина — [primaryViewLogicalWidth] через [WidgetsBinding], без
/// [BuildContext]. Observer живёт на keepAlive-инстансе; [state]
/// меняется только если breakpoint реально сменился (клавиатура /
/// высота окна не дергают UI).
///
/// Smart-экраны читают этот провайдер; dumb-виджеты пороги не знают.
/// Имя провайдера сохранено: [appBreakpointProvider].
final class AppBreakpointNotifierProvider
    extends $NotifierProvider<AppBreakpointNotifier, AppBreakpoint> {
  /// Публикует текущий [AppBreakpoint] по ширине окна.
  ///
  /// Ширина — [primaryViewLogicalWidth] через [WidgetsBinding], без
  /// [BuildContext]. Observer живёт на keepAlive-инстансе; [state]
  /// меняется только если breakpoint реально сменился (клавиатура /
  /// высота окна не дергают UI).
  ///
  /// Smart-экраны читают этот провайдер; dumb-виджеты пороги не знают.
  /// Имя провайдера сохранено: [appBreakpointProvider].
  AppBreakpointNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appBreakpointProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appBreakpointNotifierHash();

  @$internal
  @override
  AppBreakpointNotifier create() => AppBreakpointNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppBreakpoint value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppBreakpoint>(value),
    );
  }
}

String _$appBreakpointNotifierHash() =>
    r'bf94a9b6a41385c009a17041e9ff91992edcf2ae';

/// Публикует текущий [AppBreakpoint] по ширине окна.
///
/// Ширина — [primaryViewLogicalWidth] через [WidgetsBinding], без
/// [BuildContext]. Observer живёт на keepAlive-инстансе; [state]
/// меняется только если breakpoint реально сменился (клавиатура /
/// высота окна не дергают UI).
///
/// Smart-экраны читают этот провайдер; dumb-виджеты пороги не знают.
/// Имя провайдера сохранено: [appBreakpointProvider].

abstract class _$AppBreakpointNotifier extends $Notifier<AppBreakpoint> {
  AppBreakpoint build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppBreakpoint, AppBreakpoint>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppBreakpoint, AppBreakpoint>,
              AppBreakpoint,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
