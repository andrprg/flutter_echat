import 'dart:convert';

import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:flutter_echat/src/utils/exceptions/local_storage_error.dart';
import 'package:flutter_echat/src/utils/logging/logger.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Типизированное хранилище одного объекта [T] в [SharedPreferences].
///
/// Сериализует значение в JSON-строку по [key]. Живёт в data-слое;
/// ошибки маппятся в [Failure] через [LocalStorageError].
///
/// При повреждённых данных (невалидный JSON, неверный тип, сбой [fromJson])
/// ключ очищается, затем возвращается [Failure].
///
/// Пример:
/// ```dart
/// final storage = LocalStorage<UserPrefs>(
///   prefs: prefs,
///   key: 'user_prefs',
///   toJson: (data) => data.toJson(),
///   fromJson: UserPrefs.fromJson,
/// );
/// await storage.save(prefs).run();
/// final loaded = await storage.load().run(); // Either<Failure, Option<UserPrefs>>
/// ```
class LocalStorage<T extends Object> {
  LocalStorage({
    required this.prefs,
    required this.key,
    required this.toJson,
    required this.fromJson,
  });

  /// Экземпляр [SharedPreferences].
  final SharedPreferences prefs;

  /// Ключ записи в хранилище.
  final String key;

  /// Сериализация [T] → JSON-map перед записью.
  final Map<String, dynamic> Function(T data) toJson;

  /// Десериализация JSON-map → [T] после чтения.
  final T Function(Map<String, dynamic> json) fromJson;

  /// Сохраняет [data] как JSON-строку по [key].
  ///
  /// При ошибке записи — [LocalStorageError.io] → [Failure].
  TaskEither<Failure, Unit> save(T data) {
    return TaskEither.tryCatch(
      () async {
        await prefs.setString(key, jsonEncode(toJson(data)));
        return unit;
      },
      (e, st) {
        logger.e('LocalStorage($key): ошибка сохранения', error: e);
        return LocalStorageError.io(error: e).toFailure();
      },
    );
  }

  /// Читает значение по [key].
  ///
  /// - ключа нет → [Option.none];
  /// - валидные данные → [Option.of];
  /// - повреждённые данные → очистка ключа и [Failure]
  ///   ([LocalStorageError.decode] / [LocalStorageError.invalidType] /
  ///   [LocalStorageError.convert]).
  TaskEither<Failure, Option<T>> load() {
    return TaskEither<Failure, Option<T>>.Do(($) async {
      final raw = await $(
        TaskEither.tryCatch(() async => prefs.getString(key), (e, st) {
          logger.e('LocalStorage($key): ошибка чтения', error: e);
          return LocalStorageError.io(error: e).toFailure();
        }),
      );
      if (raw == null) {
        return $(TaskEither.right(Option<T>.none()));
      }

      final decoded = await $(
        TaskEither.tryCatch(() async => jsonDecode(raw), (e, st) {
          logger.e('LocalStorage($key): ошибка декодирования', error: e);
          return LocalStorageError.decode(key: key, error: e).toFailure();
        }).orElse(_clearThenLeft),
      );

      if (decoded is! Map) {
        logger.e('LocalStorage($key): значение не является Map');
        return $(
          _clearThenLeft(
            LocalStorageError.invalidType(
              key: key,
              expected: Map,
              actual: decoded.runtimeType,
            ).toFailure(),
          ),
        );
      }

      final map = await $(
        TaskEither.tryCatch(() async => Map<String, dynamic>.from(decoded), (
          e,
          st,
        ) {
          logger.e(
            'LocalStorage($key): не удалось привести к Map<String, dynamic>',
            error: e,
            stackTrace: st,
          );
          return LocalStorageError.invalidType(
            key: key,
            expected: Map<String, dynamic>,
            actual: decoded.runtimeType,
          ).toFailure();
        }).orElse(_clearThenLeft),
      );

      final value = await $(
        TaskEither.tryCatch(() async => fromJson(map), (e, st) {
          logger.e(
            'LocalStorage($key): не удалось собрать значение из JSON-map',
            error: e,
          );
          return LocalStorageError.convert(key: key, error: e).toFailure();
        }).orElse(_clearThenLeft),
      );
      return $(TaskEither.right(Option<T>.of(value)));
    });
  }

  /// После corruption: best-effort очистка ключа, затем всегда [failure].
  /// Ошибка [prefs.remove] только логируется и не подменяет исходный Failure.
  TaskEither<Failure, R> _clearThenLeft<R>(Failure failure) {
    return TaskEither(() async {
      final cleared = await _clearCorrupt().run();
      cleared.fold((clearFailure) {
        logger.e(
          'LocalStorage($key): не удалось очистить повреждённый ключ',
          error: clearFailure,
        );
      }, (_) {});
      return Left(failure);
    });
  }

  /// Удаляет [key] после обнаружения повреждённых данных.
  /// Сначала пытаемся удалить повреждённый ключ.
  /// Наружу всегда уходит ошибка чтения/разбора данных;
  /// сбой удаления ключа в результат не попадает (только лог).
  TaskEither<Failure, Unit> _clearCorrupt() {
    return TaskEither.tryCatch(() async {
      await prefs.remove(key);
      return unit;
    }, (e, st) => LocalStorageError.io(error: e).toFailure());
  }

  /// Удаляет значение по [key] (logout, сброс onboarding, reset настроек).
  ///
  /// При ошибке [SharedPreferences.remove] — [LocalStorageError.io] → [Failure].
  TaskEither<Failure, Unit> clear() => _clearCorrupt();
}

