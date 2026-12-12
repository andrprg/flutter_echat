import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences_provider.g.dart';

/// Синхронный доступ к [SharedPreferences].
///
/// Значение задаётся через `overrideWithValue` в `main` после
/// `await SharedPreferences.getInstance()`.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider должен быть переопределён в ProviderScope',
  );
}
