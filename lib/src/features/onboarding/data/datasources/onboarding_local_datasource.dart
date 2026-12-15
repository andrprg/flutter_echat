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

  /// Читает флаг онбординга из prefs.
  ///
  /// Сырой результат без UX-политики:
  /// - ключа нет → [Option.none];
  /// - есть значение → [Option.of];
  /// - ошибка I/O / decode → [Left] ([Failure]).
  /// Soft-fail (`false` → Introduce) делает [OnboardingRepository].
  TaskEither<Failure, Option<bool>> loadOnboardingSeen() =>
      _localStorage.load();

  /// Пишет `true` после завершения Introduce (Skip / Get started).
  ///
  /// Ошибку записи не скрываем — её обработает IntroduceController.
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
