import 'package:flutter/foundation.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart' as kakao;

import '../../../core/services/remote_config/remote_config_service.dart';

/// Kakao SDK 초기화를 보장하는 유틸리티.
///
/// - 앱 시작 시 초기화를 시도하지만, 로그인 경로에서 보조 초기화를 수행해
///   초기화 타이밍 문제로 인한 LateInitializationError를 방지합니다.
class KakaoInitializer {
  static bool _initialized = false;

  static void ensureInitialized() {
    if (_initialized) return;

    // 1) Remote Config 값 우선
    var key = RemoteConfigService.instance.kakaoNativeAppKey;
    // 2) 빌드타임 환경변수 폴백 (dart-define)
    key = key.isNotEmpty
        ? key
        : const String.fromEnvironment('KAKAO_NATIVE_APP_KEY', defaultValue: '');
    if (key.isEmpty) {
      if (kDebugMode) {
        print('⚠️ KakaoInitializer: kakaoNativeAppKey가 비어 있어 초기화를 건너뜁니다');
      }
      return;
    }

    try {
      kakao.KakaoSdk.init(nativeAppKey: key);
      _initialized = true;
      if (kDebugMode) {
        print('✅ KakaoInitializer: Kakao SDK 초기화 보장 완료');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ KakaoInitializer: 초기화 실패: $e');
      }
    }
  }
}
