// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loading_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Контроллер экрана Loading (холодный старт).
///
/// [build] ждёт [versionProvider] (`future`); при сбое загрузки —
/// [LoadingState.unknownVersion]. Флаг онбординга читает через repository;
/// при сбое чтения repository возвращает `false`.
/// Затем возвращает [LoadingState.initial] с фазой Start, версией и флагом.
/// Таймлайн стартует после публикации этого снимка.
///
/// По [LoadingTimings] последовательно продвигает [LoadingPhase]
/// (start → middle → done), выдерживает [LoadingTimings.doneHold] и
/// выставляет [LoadingState.destination]: Login, если онбординг уже видели,
/// иначе Introduce. Навигацию выполняет smart по [LoadingState.readyToNavigate].
///
/// Прочий сбой [build] уходит в ошибку провайдера как [Failure].

@ProviderFor(LoadingController)
final loadingControllerProvider = LoadingControllerProvider._();

/// Контроллер экрана Loading (холодный старт).
///
/// [build] ждёт [versionProvider] (`future`); при сбое загрузки —
/// [LoadingState.unknownVersion]. Флаг онбординга читает через repository;
/// при сбое чтения repository возвращает `false`.
/// Затем возвращает [LoadingState.initial] с фазой Start, версией и флагом.
/// Таймлайн стартует после публикации этого снимка.
///
/// По [LoadingTimings] последовательно продвигает [LoadingPhase]
/// (start → middle → done), выдерживает [LoadingTimings.doneHold] и
/// выставляет [LoadingState.destination]: Login, если онбординг уже видели,
/// иначе Introduce. Навигацию выполняет smart по [LoadingState.readyToNavigate].
///
/// Прочий сбой [build] уходит в ошибку провайдера как [Failure].
final class LoadingControllerProvider
    extends $AsyncNotifierProvider<LoadingController, LoadingState> {
  /// Контроллер экрана Loading (холодный старт).
  ///
  /// [build] ждёт [versionProvider] (`future`); при сбое загрузки —
  /// [LoadingState.unknownVersion]. Флаг онбординга читает через repository;
  /// при сбое чтения repository возвращает `false`.
  /// Затем возвращает [LoadingState.initial] с фазой Start, версией и флагом.
  /// Таймлайн стартует после публикации этого снимка.
  ///
  /// По [LoadingTimings] последовательно продвигает [LoadingPhase]
  /// (start → middle → done), выдерживает [LoadingTimings.doneHold] и
  /// выставляет [LoadingState.destination]: Login, если онбординг уже видели,
  /// иначе Introduce. Навигацию выполняет smart по [LoadingState.readyToNavigate].
  ///
  /// Прочий сбой [build] уходит в ошибку провайдера как [Failure].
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

String _$loadingControllerHash() => r'c9c714227870cc0969c404634aaf2a39c50afb6c';

/// Контроллер экрана Loading (холодный старт).
///
/// [build] ждёт [versionProvider] (`future`); при сбое загрузки —
/// [LoadingState.unknownVersion]. Флаг онбординга читает через repository;
/// при сбое чтения repository возвращает `false`.
/// Затем возвращает [LoadingState.initial] с фазой Start, версией и флагом.
/// Таймлайн стартует после публикации этого снимка.
///
/// По [LoadingTimings] последовательно продвигает [LoadingPhase]
/// (start → middle → done), выдерживает [LoadingTimings.doneHold] и
/// выставляет [LoadingState.destination]: Login, если онбординг уже видели,
/// иначе Introduce. Навигацию выполняет smart по [LoadingState.readyToNavigate].
///
/// Прочий сбой [build] уходит в ошибку провайдера как [Failure].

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
