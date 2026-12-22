import 'package:flutter_echat/src/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:flutter_echat/src/utils/providers/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Future<OnboardingLocalDataSource> openDatasource([
    Map<String, Object> values = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    return container.read(onboardingLocalDataSourceProvider);
  }

  test('ключа нет — Option.none', () async {
    final datasource = await openDatasource();

    final loaded = await datasource.loadOnboardingSeen().run();

    loaded.fold(
      (failure) => fail('load: $failure'),
      (option) => expect(option, const Option<bool>.none()),
    );
  });

  test('читает true из JSON seen', () async {
    final datasource = await openDatasource(<String, Object>{
      _key: '{"seen":true}',
    });

    final loaded = await datasource.loadOnboardingSeen().run();

    loaded.fold(
      (failure) => fail('load true: $failure'),
      (option) => expect(option, const Option.of(true)),
    );
  });

  test('читает false из JSON seen', () async {
    final datasource = await openDatasource(<String, Object>{
      _key: '{"seen":false}',
    });

    final loaded = await datasource.loadOnboardingSeen().run();

    loaded.fold(
      (failure) => fail('load false: $failure'),
      (option) => expect(option, const Option.of(false)),
    );
  });

  test('setOnboardingSeen пишет {"seen":true}', () async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    final datasource = container.read(onboardingLocalDataSourceProvider);

    final saved = await datasource.setOnboardingSeen().run();

    saved.fold(
      (failure) => fail('save: $failure'),
      (value) => expect(value, unit),
    );
    expect(prefs.getString(_key), '{"seen":true}');
  });

  test('битый JSON даёт Failure', () async {
    final datasource = await openDatasource(<String, Object>{_key: '{'});

    final loaded = await datasource.loadOnboardingSeen().run();

    expect(loaded.isLeft(), isTrue);
    loaded.fold(
      (failure) => expect(failure, isA<UnexpectedFailure>()),
      (_) => fail('ожидался Failure'),
    );
  });

  test('seen не bool даёт Failure', () async {
    final datasource = await openDatasource(<String, Object>{
      _key: '{"seen":"yes"}',
    });

    final loaded = await datasource.loadOnboardingSeen().run();

    expect(loaded.isLeft(), isTrue);
  });
}
