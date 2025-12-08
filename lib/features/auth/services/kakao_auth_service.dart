// import 'package:cloud_functions/cloud_functions.dart'; // Firebase Functions 사용 중단 (주석 처리)
import 'package:flutter/foundation.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart' as kakao;
import '../utils/kakao_initializer.dart';
import '../../../core/exceptions/app_exception.dart';

/// Kakao 로그인 및 인증을 처리하는 서비스 클래스입니다.
///
/// 이 서비스는 Kakao Flutter SDK를 사용하여 사용자를 인증하고,
/// Firebase 인증과 직접 연동하는 대신 백엔드 API를 통해 Kakao 사용자 정보를 처리합니다.
/// (이전에는 Firebase Custom Token 방식을 사용했으나 현재는 직접 API 처리로 변경됨)
class KakaoAuthService {
  /// Kakao를 통해 로그인 프로세스를 시작합니다.
  ///
  /// 1. Kakao OAuth를 통해 사용자를 인증합니다.
  /// 2. 인증된 Kakao 사용자 정보를 백엔드 API를 통해 처리합니다.
  /// 3. 최소한의 사용자 페이로드(Map)를 반환합니다.
  ///
  /// 이 메서드는 Firebase 인증 없이 직접 Kakao 사용자 정보를 처리하므로,
  /// 실제 사용자 인증은 상위 레이어(`AuthService`)에서 담당합니다.
  Future<Map<String, dynamic>?> signIn() async {
    try {
      debugPrint('🟡 Starting Kakao hybrid authentication...');

      // 보조 초기화 가드: SDK 미초기화 시 LateInitializationError 방지
      KakaoInitializer.ensureInitialized();

      // 1단계: Kakao OAuth를 통해 인증을 시도합니다.
      final kakaoAuthResult = await _authenticateWithKakao();
      if (kakaoAuthResult == null) {
        debugPrint('⚠️ Kakao authentication cancelled or failed');
        return null;
      }

      final kakaoUser = kakaoAuthResult['user'] as kakao.User;
      final kakaoToken = kakaoAuthResult['token'] as kakao.OAuthToken;

      debugPrint('✅ Kakao OAuth successful: ${kakaoUser.id}');
      debugPrint(
        '📊 Kakao user info: email=${kakaoUser.kakaoAccount?.email}, verified=${kakaoUser.kakaoAccount?.isEmailVerified}',
      );

      // 2단계: Kakao 사용자 정보를 직접 API로 처리합니다. (Firebase 연동 우회)
      debugPrint('🔄 Processing Kakao user data directly via API...');
      final payload = await _processKakaoUserDirectly(kakaoUser, kakaoToken);

      debugPrint('✅ Kakao hybrid authentication completed: ${kakaoUser.id}');

      // Kakao는 Firebase 인증 없이 직접 API 처리하므로 최소 페이로드 반환
      // 실제 사용자 인증은 상위 레이어(AuthService)에서 처리됨
      return payload;
    } catch (e, stackTrace) {
      debugPrint('❌ Kakao hybrid authentication failed: $e');
      debugPrint('❌ Stack trace: $stackTrace');

      // Kakao SDK에서 발생한 예외를 처리하여 사용자 친화적인 메시지를 제공합니다.
      if (e is kakao.KakaoException) {
        debugPrint('❌ KakaoException details:');
        debugPrint('   - Error message: ${e.message}');
        debugPrint('   - toString: ${e.toString()}');

        throw AppException(
          'Kakao 로그인 실패: ${_getKakaoErrorMessage(e)}',
          error: e,
          stackTrace: stackTrace,
        );
      } else {
        // 그 외 예상치 못한 오류 처리
        throw AppException(
          'Kakao 로그인 중 예상치 못한 오류가 발생했습니다.',
          error: e,
          stackTrace: stackTrace,
        );
      }
    }
  }

  /// Kakao 사용자 정보를 백엔드 API를 통해 직접 처리합니다.
  ///
  /// 이 메서드는 Kakao SDK로부터 받은 사용자 정보와 토큰을 기반으로
  /// 백엔드의 소셜 로그인 API에 사용자 생성 또는 로그인 요청을 보냅니다.
  /// 현재는 임시 페이로드를 반환하지만, 최종적으로는 `AuthRepository.socialLogin` 호출로 대체될 예정입니다.
  Future<Map<String, dynamic>> _processKakaoUserDirectly(
    kakao.User kakaoUser,
    kakao.OAuthToken kakaoToken,
  ) async {
    try {
      debugPrint('🟡 Preparing Kakao direct API payload...');

      // Kakao UID는 백엔드에서 사용자 식별자로 사용됩니다.
      final kakaoUid = 'kakao_${kakaoUser.id}';

      // Kakao에서 받은 실제 이메일 확인
      final realKakaoEmail = kakaoUser.kakaoAccount?.email ?? '';
      debugPrint('🔍 Real Kakao email from SDK: $realKakaoEmail');
      debugPrint('🔍 Email verified: ${kakaoUser.kakaoAccount?.isEmailVerified}');

      final payload = <String, dynamic>{
        'uid': kakaoUid,
        'email': realKakaoEmail, // 실제 Kakao 이메일 사용
        'nickname': kakaoUser.kakaoAccount?.profile?.nickname ?? '',
        'imageUrl': kakaoUser.kakaoAccount?.profile?.profileImageUrl ?? '',
        'provider': 'kakao',
        // Firebase Custom Token 교환(Functions)용으로 accessToken 포함
        'accessToken': kakaoToken.accessToken,
      };

      debugPrint('📦 Kakao direct payload: $payload');

      // TODO: AuthRepository.socialLogin(CreateUserRequest) 호출로 교체 예정
      // ex)
      // final repo = ref.read(authRepositoryProvider);
      // final resp = await repo.socialLogin(model: CreateUserRequest(
      //   uid: kakaoUid,
      //   nickname: payload['nickname'],
      //   email: payload['email'],
      //   provider: 'kakao',
      //   imageUrl: payload['imageUrl'],
      // ));
      // return resp.data?.toJson() ?? payload;

      // 임시로 페이로드 반환하여 상위 흐름 유지
      return payload;
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to process Kakao user directly: $e');
      throw AppException(
        'Kakao 사용자 처리 중 오류가 발생했습니다.',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Kakao 계정에서 로그아웃을 수행합니다.
  ///
  /// 사용자가 Kakao에 로그인되어 있는 경우에만 로그아웃을 시도합니다.
  /// 일반적인 로그아웃 흐름에서 호출되므로, 오류가 발생해도 예외를 던지지 않습니다.
  Future<void> signOut() async {
    try {
      // 사용자가 Kakao에 로그인되어 있는지 확인합니다.
      final tokenManager = kakao.TokenManagerProvider.instance;
      if (await tokenManager.manager.getToken() != null) {
        await kakao.UserApi.instance.logout();
        debugPrint('✅ Kakao logout successful');
      }
    } catch (e) {
      debugPrint('⚠️ Kakao logout failed (user might not be logged in): $e');
      // 일반적인 로그아웃 시 호출되므로 오류가 발생해도 예외를 던지지 않습니다.
    }
  }

  /// Kakao OAuth를 통해 사용자를 인증합니다.
  ///
  /// 기존 토큰 유효성 검사, 카카오톡 앱 로그인 시도, 카카오 계정 로그인 시도 순으로 진행됩니다.
  /// 사용자가 로그인을 취소하면 `null`을 반환합니다.
  Future<Map<String, dynamic>?> _authenticateWithKakao() async {
    kakao.OAuthToken? token;

    try {
      // 보호 차원에서 2차 보조 초기화 (중복 호출 안전)
      KakaoInitializer.ensureInitialized();
      // 1. 기존 Kakao 토큰이 있는지 확인하고 유효하다면 해당 토큰을 사용합니다.
      final tokenManager = kakao.TokenManagerProvider.instance;
      final existingToken = await tokenManager.manager.getToken();

      if (existingToken != null && existingToken.accessToken.isNotEmpty) {
        debugPrint('🎯 Using existing Kakao token (already logged in)');
        try {
          // 기존 토큰의 유효성을 검증하기 위해 사용자 정보를 가져옵니다.
          final user = await kakao.UserApi.instance.me();
          debugPrint('✅ Existing token valid, user: ${user.id}');
          return {'user': user, 'token': existingToken};
        } catch (e) {
          debugPrint(
            '⚠️ Existing token invalid, proceeding with fresh login: $e',
          );
          // 토큰이 유효하지 않으면 새로운 로그인 절차를 진행합니다.
        }
      }

      // 2. 카카오톡 앱이 설치되어 있다면 카카오톡 앱을 통한 로그인을 시도합니다.
      if (await kakao.isKakaoTalkInstalled()) {
        debugPrint('📱 Attempting Kakao Talk login...');
        try {
          token = await kakao.UserApi.instance.loginWithKakaoTalk();
          debugPrint('✅ Kakao Talk login successful');
        } catch (e) {
          debugPrint('⚠️ Kakao Talk login failed: $e');

          // 사용자가 로그인을 취소했는지 확인합니다.
          if (e is kakao.KakaoException && _isUserCancellation(e)) {
            debugPrint('ℹ️ User cancelled Kakao Talk login');
            return null;
          }

          debugPrint('🔄 Falling back to account login...');
          token = null;
        }
      }

      // 3. 카카오톡 앱 로그인이 실패했거나 설치되어 있지 않다면 카카오 계정 로그인을 시도합니다.
      if (token == null) {
        debugPrint('🌐 Attempting Kakao Account login...');
        try {
          token = await kakao.UserApi.instance.loginWithKakaoAccount();
          debugPrint('✅ Kakao Account login successful');
        } catch (e) {
          debugPrint('❌ Kakao Account login failed: $e');

          // 사용자가 로그인을 취소했는지 확인합니다.
          if (e is kakao.KakaoException && _isUserCancellation(e)) {
            debugPrint('ℹ️ User cancelled Kakao Account login');
            return null;
          }

          rethrow; // 그 외의 오류는 다시 던집니다.
        }
      }

      // 최종적으로 인증된 사용자 정보를 가져옵니다.
      final user = await kakao.UserApi.instance.me();
      debugPrint('✅ Retrieved Kakao user info: ${user.id}');

      return {'user': user, 'token': token};
    } catch (e) {
      debugPrint('❌ Kakao authentication failed: $e');

      // 사용자가 로그인을 취소했는지 확인합니다.
      if (e is kakao.KakaoException && _isUserCancellation(e)) {
        debugPrint('ℹ️ User cancelled Kakao authentication');
        return null;
      }

      // 상세한 오류 정보를 로깅합니다.
      if (e is kakao.KakaoException) {
        debugPrint('❌ KakaoException in _authenticateWithKakao:');
        debugPrint('   - Error message: ${e.message}');
        debugPrint('   - toString: ${e.toString()}');
      }

      rethrow; // 그 외의 오류는 다시 던집니다.
    }
  }

  /*
   * =====================
   * Firebase 연동 보존 코드 (주석 처리됨)
   * =====================
   * 아래 메서드들은 Kakao 인증 후 Firebase Custom Token을 생성하고 프로필을 연동하는 로직입니다.
   * 현재는 Kakao 로그인을 Firebase 인증과 직접 연동하지 않고 백엔드 API를 통해 처리하므로 사용하지 않습니다.
   * 향후 Firebase 연동 방식이 재도입될 경우 주석을 해제하고 재사용할 수 있습니다.
   */
  // Future<UserCredential> _createFirebaseUserWithCustomToken(kakao.User kakaoUser) async { /* ... */ }
  // Future<void> _updateFirebaseProfile(User firebaseUser, kakao.User kakaoUser, kakao.OAuthToken kakaoToken) async { /* ... */ }
  // Future<void> _storeKakaoMetadata(User firebaseUser, kakao.User kakaoUser, kakao.OAuthToken kakaoToken) async { /* ... */ }

  /// Kakao 예외가 사용자 취소로 인한 것인지 확인합니다.
  ///
  /// 다양한 취소 관련 문자열을 검사하여 사용자 취소 여부를 판단합니다.
  bool _isUserCancellation(kakao.KakaoException e) {
    final errorString = e.toString().toLowerCase();
    final errorMessage = e.message?.toLowerCase() ?? '';

    // 다양한 취소 지표를 확인합니다.
    return errorString.contains('canceled') ||
        errorString.contains('cancelled') ||
        errorString.contains('취소') ||
        errorString.contains('user_cancelled') ||
        errorString.contains('user cancelled') ||
        errorMessage.contains('canceled') ||
        errorMessage.contains('cancelled') ||
        errorMessage.contains('취소') ||
        errorMessage.contains('user_cancelled') ||
        errorMessage.contains('user cancelled');
  }

  /// Kakao 오류 코드를 사용자 친화적인 메시지로 변환합니다.
  ///
  /// 네트워크 오류, 서버 오류, 잘못된 요청 등 일반적인 Kakao 오류에 대한
  /// 번역된 메시지를 제공합니다.
  String _getKakaoErrorMessage(kakao.KakaoException e) {
    final errorString = e.toString().toLowerCase();
    if (_isUserCancellation(e)) {
      return '로그인이 취소되었습니다.';
    } else if (errorString.contains('network')) {
      return '네트워크 연결을 확인해주세요.';
    } else if (errorString.contains('server')) {
      return 'Kakao 서버에 일시적인 문제가 있습니다.';
    } else if (errorString.contains('invalid')) {
      return '잘못된 요청입니다.';
    } else if (errorString.contains('access_denied')) {
      return '접근이 거부되었습니다.';
    } else {
      return 'Kakao 로그인 중 오류가 발생했습니다.';
    }
  }
}
