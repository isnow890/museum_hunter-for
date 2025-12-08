part of 'auth_notifier_provider.dart';

extension AuthNotifierKakaoX on AuthNotifier {
  Future<bool> _checkKakaoTokenValidity() async {
    try {
      final tokenManager = kakao.TokenManagerProvider.instance;
      final token = await tokenManager.manager.getToken();

      if (token != null && token.accessToken.isNotEmpty) {
        try {
          await kakao.UserApi.instance.me();
          return true;
        } catch (_) {
          return false;
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _restoreKakaoUserState() async {
    try {
      final kakaoUser = await kakao.UserApi.instance.me();
      final repo = ref.read(authRepositoryProvider);
      final kakaoUid = 'kakao_${kakaoUser.id}';

      // 위치 정보는 로그인 후 대시보드에서 업데이트 (로그인 속도 우선)
      debugPrint('ℹ️ Kakao 복원: 위치 없이 빠른 로그인 진행 (위치는 나중에 업데이트)');
      double? latitude;
      double? longitude;

      final request = CreateUserRequest(
        uid: kakaoUid,
        nickname: kakaoUser.kakaoAccount?.profile?.nickname ?? '카카오 사용자',
        email: kakaoUser.kakaoAccount?.email ?? '',
        provider: 'kakao',
        imageUrl: kakaoUser.kakaoAccount?.profile?.profileImageUrl ?? '',
        latitude: latitude,
        longitude: longitude,
        deviceToken: PushNotificationHandler.fcmToken,
        reservationAlerts: true,
        promotionAlerts: false,
        recommendationAlerts: true,
        noticeAlerts: true,
      );

      final response = await repo.socialLogin(model: request);
      if (response.isSuccess && response.data != null) {
        await _finalizeLogin(
          user: response.data!.user,
          children: response.data!.children,
          provider: 'Kakao',
        );

        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> signInWithKakao() async {
    try {
      final app_auth.AuthService appAuth = app_auth.AuthService(ref);
      final ok = await appAuth.signInWithKakao();
      if (ok) {
        state = const AsyncValue.data(true);
        showToast('카카오로 로그인하였습니다');
        // signInWithKakao() 성공 후에는 이미 globalNotifierProvider가 설정되어 있음
        final globalUser = ref.read(globalNotifierProvider);
        if (globalUser != null) {
          await _checkChildInfoAfterLogin(appAuth, globalUser.uid);
        }
      }
    } catch (e) {
      rethrow;
    }
  }
}
