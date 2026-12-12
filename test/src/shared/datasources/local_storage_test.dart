import 'package:flutter_echat/src/shared/datasources/local_storage.dart';
import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:flutter_echat/src/utils/exceptions/local_storage_error.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

const _key = 'user_prefs';
const _otherKey = 'other';
const _prefsPrefix = 'flutter.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(const <String, Object>{});
  });

  tearDown(SharedPreferences.resetStatic);

  group('LocalStorage.save', () {
    test('записывает JSON и не трогает чужие ключи', () async {
      final prefs = await _open();
      await prefs.setString(_otherKey, 'keep');
      final storage = _storage(prefs);
      const data = _Stored(name: 'Анна', count: 2);

      final saved = await storage.save(data).run();

      saved.fold(
        (failure) => fail('save: $failure'),
        (value) => expect(value, unit),
      );
      expect(prefs.getString(_key), '{"name":"Анна","count":2}');
      expect(prefs.getString(_otherKey), 'keep');
    });

    test('повторная запись заменяет значение', () async {
      final prefs = await _open();
      final storage = _storage(prefs);

      await storage.save(const _Stored(name: 'Анна', count: 1)).run();
      final saved = await storage
          .save(const _Stored(name: 'Борис', count: 3))
          .run();

      expect(saved.isRight(), isTrue);
      expect(prefs.getString(_key), '{"name":"Борис","count":3}');
    });

    test('сбой toJson даёт io, ключ остаётся пустым', () async {
      final prefs = await _open();
      final storage = _storage(
        prefs,
        toJson: (_) => throw StateError('сбой сериализации'),
      );

      final saved = await storage
          .save(const _Stored(name: 'Анна', count: 1))
          .run();

      _expectIo(saved, isA<StateError>());
      expect(prefs.getString(_key), isNull);
    });

    test('сбой setString даёт io', () async {
      final store = _ThrowingPrefsStore(throwOnSet: true);
      final prefs = await _openWith(store);
      final storage = _storage(prefs);

      final saved = await storage
          .save(const _Stored(name: 'Анна', count: 1))
          .run();

      _expectIo(saved, isA<_PrefsBoom>());
      expect(store.data.containsKey('$_prefsPrefix$_key'), isFalse);
    });
  });

  group('LocalStorage.load', () {
    test('ключа нет — Option.none, fromJson не вызывается', () async {
      final prefs = await _open();
      var fromJsonCalls = 0;
      final storage = _storage(
        prefs,
        fromJson: (json) {
          fromJsonCalls += 1;
          return _Stored.fromJson(json);
        },
      );

      final loaded = await storage.load().run();

      loaded.fold(
        (failure) => fail('load: $failure'),
        (option) => expect(option, const Option<_Stored>.none()),
      );
      expect(fromJsonCalls, 0);
    });

    test('читает ранее сохранённое значение', () async {
      final prefs = await _open();
      final storage = _storage(prefs);
      const data = _Stored(name: 'Анна', count: 2);
      await storage.save(data).run();

      final loaded = await storage.load().run();

      loaded.fold(
        (failure) => fail('load: $failure'),
        (option) => expect(option, Option<_Stored>.of(data)),
      );
      expect(prefs.getString(_key), isNotNull);
    });

    test('невалидный JSON даёт decode и очищает ключ', () async {
      final prefs = await _open(<String, Object>{_key: '{'});
      final storage = _storage(prefs);

      final loaded = await storage.load().run();

      _expectDecode(loaded);
      expect(prefs.getString(_key), isNull);
      final again = await storage.load().run();
      again.fold(
        (failure) => fail('повторное чтение: $failure'),
        (option) => expect(option.isNone(), isTrue),
      );
    });

    test('JSON не является объектом — invalidType и ключ очищается', () async {
      final prefs = await _open(<String, Object>{_key: '[1,2]'});
      final storage = _storage(prefs);

      final loaded = await storage.load().run();

      _expectInvalidType(loaded, actual: List<dynamic>);
      expect(prefs.getString(_key), isNull);
    });

    test('сбой fromJson даёт convert и очищает ключ', () async {
      final prefs = await _open(<String, Object>{_key: '{"a":1}'});
      final storage = _storage(prefs);

      final loaded = await storage.load().run();

      _expectConvert(loaded);
      expect(prefs.getString(_key), isNull);
    });

    test('нестроковое значение даёт io, данные остаются', () async {
      final prefs = await _open(<String, Object>{_key: 7});
      final storage = _storage(prefs);

      final loaded = await storage.load().run();

      _expectIo(loaded, isA<TypeError>());
      expect(prefs.get(_key), 7);

      final again = await storage.load().run();
      _expectIo(again, isA<TypeError>());
    });

    test('сбой очистки после порчи возвращает исходный decode', () async {
      final store = _ThrowingPrefsStore(throwOnRemove: true)
        ..data['$_prefsPrefix$_key'] = '{';
      final prefs = await _openWith(store);
      final storage = _storage(prefs);

      final loaded = await storage.load().run();

      _expectDecode(loaded);
      expect(store.data['$_prefsPrefix$_key'], '{');
    });
  });

  group('LocalStorage.clear', () {
    test('удаляет свой ключ и не трогает остальные', () async {
      final prefs = await _open();
      final storage = _storage(prefs);
      await storage.save(const _Stored(name: 'Анна', count: 1)).run();
      await prefs.setString(_otherKey, 'keep');

      final cleared = await storage.clear().run();

      cleared.fold(
        (failure) => fail('clear: $failure'),
        (value) => expect(value, unit),
      );
      expect(prefs.getString(_key), isNull);
      expect(prefs.getString(_otherKey), 'keep');
    });

    test('удаление отсутствующего ключа — успех', () async {
      final prefs = await _open();
      final storage = _storage(prefs);

      final cleared = await storage.clear().run();

      expect(cleared.isRight(), isTrue);
    });

    test('сбой remove даёт io', () async {
      final store = _ThrowingPrefsStore(throwOnRemove: true)
        ..data['$_prefsPrefix$_key'] = '{"name":"Анна","count":1}';
      final prefs = await _openWith(store);
      final storage = _storage(prefs);

      final cleared = await storage.clear().run();

      _expectIo(cleared, isA<_PrefsBoom>());
      expect(store.data['$_prefsPrefix$_key'], '{"name":"Анна","count":1}');
    });
  });
}

/// Минимальная модель для сериализации в тестах [LocalStorage].
class _Stored {
  const _Stored({required this.name, required this.count});

  final String name;
  final int count;

  Map<String, dynamic> toJson() => {'name': name, 'count': count};

  static _Stored fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final count = json['count'];
    if (name is! String || count is! int) {
      throw const FormatException('некорректные поля');
    }
    return _Stored(name: name, count: count);
  }

  @override
  bool operator ==(Object other) =>
      other is _Stored && other.name == name && other.count == count;

  @override
  int get hashCode => Object.hash(name, count);

  @override
  String toString() => '_Stored($name, $count)';
}

/// Сбой платформенного store в тестах записи и удаления.
class _PrefsBoom implements Exception {
  const _PrefsBoom();
}

/// In-memory store: по флагу бросает [_PrefsBoom] из setValue или remove.
///
/// Ключи в [data] хранятся с префиксом `flutter.`, как их видит legacy API.
class _ThrowingPrefsStore extends SharedPreferencesStorePlatform {
  _ThrowingPrefsStore({this.throwOnSet = false, this.throwOnRemove = false});

  final bool throwOnSet;
  final bool throwOnRemove;
  final Map<String, Object> data = <String, Object>{};

  @override
  Future<bool> clear() async => true;

  @override
  Future<Map<String, Object>> getAll() async => Map<String, Object>.from(data);

  @override
  Future<bool> remove(String key) async {
    if (throwOnRemove) {
      throw const _PrefsBoom();
    }
    data.remove(key);
    return true;
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (throwOnSet) {
      throw const _PrefsBoom();
    }
    data[key] = value;
    return true;
  }
}

Future<SharedPreferences> _open([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<SharedPreferences> _openWith(_ThrowingPrefsStore store) {
  SharedPreferencesStorePlatform.instance = store;
  return SharedPreferences.getInstance();
}

LocalStorage<_Stored> _storage(
  SharedPreferences prefs, {
  Map<String, dynamic> Function(_Stored data)? toJson,
  _Stored Function(Map<String, dynamic> json)? fromJson,
}) {
  return LocalStorage<_Stored>(
    prefs: prefs,
    key: _key,
    toJson: toJson ?? (data) => data.toJson(),
    fromJson: fromJson ?? _Stored.fromJson,
  );
}

LocalStorageError _takeError<T>(Either<Failure, T> either) {
  return either.fold((failure) {
    expect(failure, isA<UnexpectedFailure>());
    final error = (failure as UnexpectedFailure).error;
    expect(error, isA<LocalStorageError>());
    return error as LocalStorageError;
  }, (_) => fail('ожидался Failure'));
}

void _expectDecode<T>(Either<Failure, T> either) {
  _takeError(either).when(
    invalidType: (_, __, ___) => fail('ожидался decode'),
    decode: (key, cause) {
      expect(key, _key);
      expect(cause, isA<FormatException>());
    },
    io: (_) => fail('ожидался decode'),
    convert: (_, __) => fail('ожидался decode'),
  );
}

void _expectInvalidType<T>(Either<Failure, T> either, {required Type actual}) {
  _takeError(either).when(
    invalidType: (key, expected, actualType) {
      expect(key, _key);
      expect(expected, Map);
      expect(actualType, actual);
    },
    decode: (_, __) => fail('ожидался invalidType'),
    io: (_) => fail('ожидался invalidType'),
    convert: (_, __) => fail('ожидался invalidType'),
  );
}

void _expectConvert<T>(Either<Failure, T> either) {
  _takeError(either).when(
    invalidType: (_, __, ___) => fail('ожидался convert'),
    decode: (_, __) => fail('ожидался convert'),
    io: (_) => fail('ожидался convert'),
    convert: (key, cause) {
      expect(key, _key);
      expect(cause, isA<FormatException>());
      expect((cause as FormatException).message, 'некорректные поля');
    },
  );
}

void _expectIo<T>(Either<Failure, T> either, Matcher cause) {
  _takeError(either).when(
    invalidType: (_, __, ___) => fail('ожидался io'),
    decode: (_, __) => fail('ожидался io'),
    io: (error) => expect(error, cause),
    convert: (_, __) => fail('ожидался io'),
  );
}
