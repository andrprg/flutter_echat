import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'local_storage_error.freezed.dart';

/// Внутренняя ошибка локального хранилища (SharedPreferences и т.п.).
///
/// Тип data-слоя: наружу не отдаётся. В [Failure] переводится через [toFailure]
/// в `LocalStorage` или DataSource. Repository и UI видят только [Failure].
@freezed
sealed class LocalStorageError with _$LocalStorageError {
  const LocalStorageError._();

  /// Значение по ключу есть, но runtime-тип не совпал с ожидаемым
  /// (например, ждали `Map`, получили другой тип).
  const factory LocalStorageError.invalidType({
    required String key,
    required Type expected,
    required Type actual,
  }) = _InvalidType;

  /// Не удалось декодировать JSON-строку по ключу (`jsonDecode`).
  const factory LocalStorageError.decode({
    required String key,
    required Object error,
  }) = _Decode;

  /// Сбой чтения, записи или удаления ключа в хранилище.
  const factory LocalStorageError.io({required Object error}) = _Io;

  /// Не удалось собрать значение из JSON-map (`fromJson`).
  const factory LocalStorageError.convert({required String key, required Object error}) = _Convert;

  /// Единственный мост в домен. Вызывать в `LocalStorage` или DataSource,
  /// до выхода в repository и UI.
  ///
  /// `invalidType`, `decode`, `io` и `convert` становятся [Failure.unexpected].
  Failure toFailure() => switch (this) {
        _InvalidType() || _Decode() || _Io() || _Convert() => Failure.unexpected(this),
      };
}
