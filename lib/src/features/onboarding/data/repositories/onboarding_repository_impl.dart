import 'package:flutter_echat/src/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:flutter_echat/src/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:flutter_echat/src/utils/logging/logger.dart';
import 'package:fpdart/fpdart.dart';

/// Реализация [OnboardingRepository] поверх [OnboardingLocalDataSource].
///
/// - [isOnboardingSeen] — `Future<bool>`: soft-fail при ошибке чтения
///   (`false` → Loading снова на Introduce). Политика здесь, не в datasource.
/// - [setOnboardingSeen] — `Either<Failure, Unit>`; ошибку записи не глотаем
///   (обрабатывает IntroduceController).
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._localDataSource);

  final OnboardingLocalDataSource _localDataSource;

  @override
  Future<bool> isOnboardingSeen() async {
    final result = await _localDataSource.loadOnboardingSeen().run();
    return result.fold(
      (failure) {
        logger.w(
          'OnboardingRepository.isOnboardingSeen: soft-fail → false '
          '(${failure.displayMessage})',
        );
        return false;
      },
      (option) => option.match(() => false, (seen) => seen),
    );
  }

  @override
  Future<Either<Failure, Unit>> setOnboardingSeen() =>
      _localDataSource.setOnboardingSeen().run();
}
