import 'package:flutter_echat/src/shared/datasources/local_storage.dart';
import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:flutter_echat/src/utils/providers/shared_preferences_provider.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_local_datasource.g.dart';

const _onboardingSeenKey = 'onboarding_seen';

class OnboardingLocalDataSource {
  OnboardingLocalDataSource(this._localStorage);

  final LocalStorage<bool> _localStorage;

  /// Читает флаг онбординга.
  ///
  /// `false`, если ключа нет, значение `false` или чтение упало
  /// (I/O / битый JSON) — soft cold start: снова Introduce.
  Future<bool> isOnboardingSeen() async {
    final result = await _localStorage.load().run();
    return result.fold(
      (_) => false,
      (option) => option.match(() => false, (seen) => seen),
    );
  }

  /// Пишет `true` после завершения Introduce (Skip / Get started).
  ///
  /// Ошибку записи не глотает — [Left] обрабатывает IntroduceController.
  TaskEither<Failure, Unit> setOnboardingSeen() => _localStorage.save(true);
}

bool _seenFromJson(Map<String, dynamic> json) {
  final seen = json['seen'];
  if (seen is! bool) {
    throw FormatException(
      'Ожидался bool в поле seen, получено: ${seen.runtimeType}',
    );
  }
  return seen;
}

@Riverpod(keepAlive: true)
OnboardingLocalDataSource onboardingLocalDataSource(Ref ref) {
  final localStorage = LocalStorage<bool>(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _onboardingSeenKey,
    toJson: (data) => {'seen': data},
    fromJson: _seenFromJson,
  );
  return OnboardingLocalDataSource(localStorage);
}
