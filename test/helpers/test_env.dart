import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 통합 테스트용 ProviderContainer 생성 헬퍼.
/// 외부 의존성(Mock/Fake)을 Provider override로 주입할 수 있도록 합니다.
class TestEnv {
  /// override 목록을 받아 테스트용 컨테이너를 생성합니다.
  static ProviderContainer createContainer({
    List<Override> overrides = const [],
  }) {
    return ProviderContainer(overrides: overrides);
  }

  /// 공용으로 재사용 가능한 빈 오버라이드 세트.
  static const List<Override> emptyOverrides = [];
}

/// 사용 예시 (Mock 주입):
///
/// final container = TestEnv.createContainer(overrides: [
///   // 예: 위치 서비스 고정 좌표 Mock
///   // locationServiceProvider.overrideWithValue(FakeLocationService()),
///   // 예: API 클라이언트 Stub
///   // apiClientProvider.overrideWithValue(FakeApiClient()),
/// ]);
///
/// 위 주석의 심볼들은 실제 프로젝트의 Provider에 맞춰 테스트 작성 시 채워 넣으세요.
