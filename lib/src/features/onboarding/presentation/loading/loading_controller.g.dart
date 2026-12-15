// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loading_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Контроллер экрана Loading (холодный старт).
///
/// Читает build number и флаг онбординга через repository, затем по
/// [LoadingTimings] последовательно продвигает [LoadingPhase]
/// (start → middle → done) и выставляет [LoadingState.destination]
/// (Introduce или Login). Навигацию выполняет smart по
/// [LoadingState.readyToNavigate].

@ProviderFor(LoadingController)
final loadingControllerProvider = LoadingControllerProvider._();

/// Контроллер экрана Loading (холодный старт).
///
/// Читает build number и флаг онбординга через repository, затем по
/// [LoadingTimings] последовательно продвигает [LoadingPhase]
/// (start → middle → done) и выставляет [LoadingState.destination]
/// (Introduce или Login). Навигацию выполняет smart по
/// [LoadingState.readyToNavigate].
final class LoadingControllerProvider
    extends $AsyncNotifierProvider<LoadingController, LoadingState> {
  /// Контроллер экрана Loading (холодный старт).
  ///
  /// Читает build number и флаг онбординга через repository, затем по
  /// [LoadingTimings] последовательно продвигает [LoadingPhase]
  /// (start → middle → done) и выставляет [LoadingState.destination]
  /// (Introduce или Login). Навигацию выполняет smart по
  /// [LoadingState.readyToNavigate].
  LoadingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'loadingControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$loadingControllerHash();

  @$internal
  @override
  LoadingController create() => LoadingController();
}

String _$loadingControllerHash() => r'09d122a38bdebf18d89e8c9197d63275e37c3ec8';

/// Контроллер экрана Loading (холодный старт).
///
/// Читает build number и флаг онбординга через repository, затем по
/// [LoadingTimings] последовательно продвигает [LoadingPhase]
/// (start → middle → done) и выставляет [LoadingState.destination]
/// (Introduce или Login). Навигацию выполняет smart по
/// [LoadingState.readyToNavigate].

abstract class _$LoadingController extends $AsyncNotifier<LoadingState> {
  FutureOr<LoadingState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<LoadingState>, LoadingState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<LoadingState>, LoadingState>,
              AsyncValue<LoadingState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
