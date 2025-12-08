part of 'auth_notifier_provider.dart';

extension AuthNotifierChildInfoX on AuthNotifier {
  Future<void> _checkChildInfoAfterLogin(
    app_auth.AuthService authService,
    String uid,  // UID를 파라미터로 받음
  ) async {
    if (_isCheckingChildInfo) {
      debugPrint('⚠️ 자녀 정보 확인이 이미 진행중입니다. 중복 호출 방지');
      return;
    }

    _isCheckingChildInfo = true;

    try {
      if (uid.isEmpty) {
        debugPrint('❌ 사용자 UID가 없어서 자녀 정보를 확인할 수 없습니다');
        return;
      }

      debugPrint('🔄 로그인 후 자녀 프로필 확인 시작: $uid');

      // 자녀 프로필 직접 읽기 (이미 로그인 시 주입됨)
      final childProfiles = ref.read(childProfileNotifierProvider);
      final hasChildProfiles = childProfiles.isNotEmpty;

      debugPrint('👶 현재 자녀 프로필 수: ${childProfiles.length}');
      debugPrint('👶 자녀 프로필 확인 결과: $hasChildProfiles');

      if (!hasChildProfiles) {
        debugPrint('📋 자녀 정보가 없습니다. 자녀 등록 플래그 설정');
        ref.read(childRegistrationCheckNotifierProvider.notifier).setNeedsChildRegistrationDialog();
      } else {
        debugPrint('✅ 자녀 정보가 있습니다. 등록 플래그 제거');
        ref.read(childRegistrationCheckNotifierProvider.notifier).clearChildRegistrationDialog();
      }
    } catch (e) {
      debugPrint('❌ 자녀 정보 확인 중 오류: $e');
      ref.read(childRegistrationCheckNotifierProvider.notifier).setNeedsChildRegistrationDialog();
    } finally {
      _isCheckingChildInfo = false;
    }
  }
}
