import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'child_registration_check_provider.g.dart';

/// 소셜 로그인 후 자녀 등록 안내 다이얼로그 표시 여부를 관리하는 Provider
@Riverpod(keepAlive: true)
class ChildRegistrationCheckNotifier extends _$ChildRegistrationCheckNotifier {
  @override
  bool build() => false;

  /// 자녀 등록 안내 다이얼로그를 표시해야 함을 설정
  void setNeedsChildRegistrationDialog() {
    debugPrint('🔔 [ChildRegistration] 자녀 등록 필요 플래그 설정: true');
    state = true;
  }

  /// 자녀 등록 안내 다이얼로그 표시 완료 후 상태 초기화
  void clearChildRegistrationDialog() {
    debugPrint('🔔 [ChildRegistration] 자녀 등록 플래그 초기화: false');
    state = false;
  }

  /// 현재 자녀 등록 안내 다이얼로그 표시가 필요한지 여부
  bool get needsDialog => state;
}