import 'package:flutter_echat/src/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:flutter_echat/src/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:flutter_echat/src/shared/datasources/local_storage.dart';
import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'onboarding_seen';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(const <String, Object>{});
  });

  tearDown(SharedPreferences.resetStatic);

  Future<OnboardingRepositoryImpl> openRepository([
    Map<String, Object> values = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    final datasource = OnboardingLocalDataSource(
      LocalStorage<bool>(
        prefs: prefs,
        key: _key,
        toJson: (data) => {'seen': data},
        fromJson: (json) {
          final seen = json['seen'];
          if (seen is! bool) {
            throw FormatException(
              'Ожидался bool в поле seen, получено: ${seen.runtimeType}',
            );
          }
          return seen;
        },
      ),
    );
    return OnboardingRepositoryImpl(datasource);
  }

  test('ключа нет — false, как у нового пользователя', () async {
    final repository = await openRepository();

    expect(await repository.isOnboardingSeen(), isFalse);
  });

  test('сохранённый true читается как true', () async {
    final repository = await openRepository(<String, Object>{
      _key: '{"seen":true}',
    });

    expect(await repository.isOnboardingSeen(), isTrue);
  });

  test('сохранённый false читается как false', () async {
    final repository = await openRepository(<String, Object>{
      _key: '{"seen":false}',
    });

    expect(await repository.isOnboardingSeen(), isFalse);
  });

  test('ошибка чтения даёт soft-fail false', () async {
    final repository = await openRepository(<String, Object>{_key: '{'});

    expect(await repository.isOnboardingSeen(), isFalse);
  });

  test('setOnboardingSeen пишет флаг и возвращает Right', () async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final repository = OnboardingRepositoryImpl(
      OnboardingLocalDataSource(
        LocalStorage<bool>(
          prefs: prefs,
          key: _key,
          toJson: (data) => {'seen': data},
          fromJson: (json) => json['seen']! as bool,
        ),
      ),
    );

    final saved = await repository.setOnboardingSeen();

    expect(saved, right<Failure, Unit>(unit));
    expect(prefs.getString(_key), '{"seen":true}');
    expect(await repository.isOnboardingSeen(), isTrue);
  });

  test('ошибка записи setOnboardingSeen не глотается', () async {
    final repository = OnboardingRepositoryImpl(_FailingSaveDataSource());

    final saved = await repository.setOnboardingSeen();

    expect(saved.isLeft(), isTrue);
    saved.fold(
      (failure) => expect(failure, isA<UnexpectedFailure>()),
      (_) => fail('ожидался Failure'),
    );
  });
}

/// Datasource, у которого запись всегда падает.
class _FailingSaveDataSource extends OnboardingLocalDataSource {
  _FailingSaveDataSource()
    : super(
        LocalStorage<bool>(
          prefs: _UnusablePrefs(),
          key: _key,
          toJson: (data) => {'seen': data},
          fromJson: (json) => true,
        ),
      );

  @override
  TaskEither<Failure, Unit> setOnboardingSeen() {
    return TaskEither.left(Failure.unexpected(StateError('запись недоступна')));
  }
}

/// Заглушка prefs: конструктор LocalStorage требует экземпляр, методы не зовутся.
class _UnusablePrefs implements SharedPreferences {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
