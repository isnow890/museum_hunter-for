import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upgrader/upgrader.dart';
import '../remote_config/remote_config_service.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Upgrader 인스턴스를 제공하는 Riverpod Provider
final upgraderProvider = Provider<Upgrader>((ref) {
  final rc = RemoteConfigService.instance;

  // 단순 버전 관리 (안드로이드, iOS 동일)
  final minVersion = rc.minVersion;
  final latestVersion = rc.latestVersion;
  final isForce = rc.forceUpdate;

  // 디버깅을 위한 로그 출력
  if (kDebugMode) {
    debugPrint('🔄 [Upgrader] Remote Config 값들:');
    debugPrint('   - minVersion: $minVersion');
    debugPrint('   - latestVersion: $latestVersion');
    debugPrint('   - forceUpdate: $isForce');
  }

  // forceUpdate가 true면 최신 버전을 최소 버전으로 간주하여 사실상 강제 업데이트로 유도
  final effectiveMin = isForce && latestVersion.isNotEmpty
      ? latestVersion
      : minVersion;

  if (kDebugMode) {
    debugPrint('   - effectiveMin: $effectiveMin');
  }

  final upgrader = Upgrader(
    countryCode: 'KR',
    minAppVersion: effectiveMin,
    durationUntilAlertAgain: const Duration(days: 1),
    debugDisplayAlways: true, // 강제로 true 설정하여 디버그 모드에서 항상 표시
    debugLogging: kDebugMode,
    // 스토어 링크는 Upgrader 기본 동작을 사용합니다. (패키지명/번들로 탐지)
    // 필요 시 iOS App Store ID/커스텀 onUpdate 핸들링을 추가해 명시적 URL로 이동시킬 수 있습니다.
  );

  // 디버깅을 위한 추가 로그
  if (kDebugMode) {
    debugPrint('🔄 [Upgrader] 인스턴스 생성 완료');

    // 현재 앱 버전 정보 확인
    PackageInfo.fromPlatform().then((packageInfo) {
      debugPrint('📱 [PackageInfo] 현재 앱 버전: ${packageInfo.version}');
      debugPrint('📱 [PackageInfo] 빌드 번호: ${packageInfo.buildNumber}');
      debugPrint(
        '🔄 [Upgrader] minAppVersion과 비교: $effectiveMin vs ${packageInfo.version}',
      );
    });
  }

  return upgrader;
});
