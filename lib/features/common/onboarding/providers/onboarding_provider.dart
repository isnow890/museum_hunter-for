import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/local_storage_provider.dart';
import '../../../../core/storage/storage_keys.dart';

part 'onboarding_provider.g.dart';

class OnboardingService {
  final Ref ref;

  OnboardingService(this.ref);

  Future<bool> isFirstLaunch() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    return prefs.getBool(StorageKeys.isFirstLaunch) ?? true;
  }

  Future<void> setFirstLaunchCompleted() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(StorageKeys.isFirstLaunch, false);
  }
}

/// 온보딩 서비스 Provider
final onboardingServiceProvider = Provider<OnboardingService>((ref) {
  return OnboardingService(ref);
});

// 캐시된 초기 실행 상태 프로바이더
@riverpod
Future<bool> isFirstLaunch(Ref ref) {
  final service = OnboardingService(ref);
  return service.isFirstLaunch();
}
