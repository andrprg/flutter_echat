// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Конфиг [GoRouter]: дерево маршрутов и (позже) auth guards.
///
/// Имена маршрутов — [AppRoute] в `app_routes.dart`.

@ProviderFor(AppRouter)
final appRouterProvider = AppRouterProvider._();

/// Конфиг [GoRouter]: дерево маршрутов и (позже) auth guards.
///
/// Имена маршрутов — [AppRoute] в `app_routes.dart`.
final class AppRouterProvider extends $NotifierProvider<AppRouter, GoRouter> {
  /// Конфиг [GoRouter]: дерево маршрутов и (позже) auth guards.
  ///
  /// Имена маршрутов — [AppRoute] в `app_routes.dart`.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  AppRouter create() => AppRouter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'9c68050c646068593bb5788e8821ae31575ffe11';

/// Конфиг [GoRouter]: дерево маршрутов и (позже) auth guards.
///
/// Имена маршрутов — [AppRoute] в `app_routes.dart`.

abstract class _$AppRouter extends $Notifier<GoRouter> {
  GoRouter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GoRouter, GoRouter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GoRouter, GoRouter>,
              GoRouter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
