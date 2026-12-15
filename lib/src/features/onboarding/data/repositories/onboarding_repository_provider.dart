import 'package:flutter_echat/src/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:flutter_echat/src/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:flutter_echat/src/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_repository_provider.g.dart';

/// Провайдер [OnboardingRepository] (`keepAlive`).
@Riverpod(keepAlive: true)
OnboardingRepository onboardingRepository(Ref ref) {
  final localDataSource = ref.watch(onboardingLocalDataSourceProvider);
  return OnboardingRepositoryImpl(localDataSource);
}
