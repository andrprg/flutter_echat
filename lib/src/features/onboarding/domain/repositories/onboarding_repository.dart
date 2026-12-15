import 'package:flutter_echat/src/utils/exceptions/failures.dart';
import 'package:fpdart/fpdart.dart';

abstract class OnboardingRepository {
  /// Soft-fail при ошибке чтения / отсутствии ключа → `false`
  /// (Loading снова ведёт на Introduce). Не [Either]: для cold-start
  /// «нет надёжного флага» и «не видели» — один UX.
  Future<bool> isOnboardingSeen();

  /// Ошибку записи не глотаем — обрабатывает IntroduceController.
  Future<Either<Failure, Unit>> setOnboardingSeen();
}
