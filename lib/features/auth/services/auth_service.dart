import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart'
    as firebase_auth; // 구글/애플 로그인에 필요
import 'package:cloud_functions/cloud_functions.dart'; // 사용자 삭제 기능에 필요

import '../providers/global_notifier_provider.dart';
import '../../../core/services/remote_config/remote_config_service.dart';
import '../../../core/exceptions/app_exception.dart';
import '../../../core/auth/firebase_auth_service.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../../core/services/notification/push_notification_handler.dart';
import 'kakao_auth_service.dart';
import '../repositories/auth_repository.dart';
import '../models/auth.dart';
import '../../mypage/providers/child_profile_provider.dart';

class AuthService {
  final Ref _ref;
  AuthService(this._ref);

  final callbackUrl = 'com.isnow890.museumhunter://login-callback/';

  // Firebase 인증 서비스들
  final firebase_auth.FirebaseAuth _auth =
      firebase_auth.FirebaseAuth.instance; // 구글/애플 로그인에 필요
  final FirebaseAuthService _firebaseAuthService = FirebaseAuthService();

  // 구글 로그인 (Firebase 기반)
  Future<bool> signInWithGoogle() async {
    try {
      debugPrint('🔵 Firebase Google 로그인 시도...');
      if (kReleaseMode) print('🔍 [RELEASE] Google login started');

      // 최소 대기 시간을 위한 시작 시간 기록
      final startTime = DateTime.now();

      final userCredential = await _firebaseAuthService.signInWithGoogle();

      if (userCredential != null && userCredential.user != null) {
        debugPrint('✅ Firebase Google 로그인 성공: ${userCredential.user!.uid}');
        debugPrint('📧 사용자 이메일: ${userCredential.user!.email}');
        if (kReleaseMode)
          print(
            '🔍 [RELEASE] Google login success: ${userCredential.user!.uid}',
          );

        // 최소 대기 시간 보장
        final elapsed = DateTime.now().difference(startTime).inMilliseconds;
        const minWaitTime = Duration(milliseconds: 1200); // 최소 1.2초 대기
        final remainingWait = minWaitTime.inMilliseconds - elapsed;

        if (remainingWait > 0) {
          await Future.delayed(Duration(milliseconds: remainingWait));
        }

        if (kReleaseMode) print('🔍 [RELEASE] Google login completed');
        return true;
      } else {
        debugPrint('❌ Firebase Google 로그인 실패: UserCredential이 null');
        if (kReleaseMode)
          print('🚨 [RELEASE] Google login failed: UserCredential null');
        return false;
      }
    } catch (e, stack) {
      debugPrint('❌ Firebase Google 로그인 오류: $e');
      if (kReleaseMode) print('🚨 [RELEASE] Google login error: $e');
      throw AppAuthException('Google 로그인에 실패했습니다', error: e, stackTrace: stack);
    }
  }

  // 카카오 로그인 (직접 API 방식 - Firebase 우회)
  Future<bool> signInWithKakao() async {
    try {
      debugPrint('🟡 Kakao 직접 로그인 시도 (Firebase Custom Token 사용 안함)...');
      if (kReleaseMode) print('🔍 [RELEASE] Kakao direct login started');

      // 1) Kakao OAuth 진행 (SDK)
      final kakao = KakaoAuthService();
      final kakaoPayload = await kakao.signIn();
      if (kakaoPayload == null) {
        debugPrint('ℹ️ Kakao 로그인 취소 또는 실패');
        if (kReleaseMode)
          print('🚨 [RELEASE] Kakao login failed: payload null');
        return false;
      }

      final kakaoUid = kakaoPayload['uid'] as String? ?? '';
      final kakaoEmail = kakaoPayload['email'] as String? ?? '';
      final kakaoNickname = kakaoPayload['nickname'] as String? ?? '';
      final kakaoImageUrl = kakaoPayload['imageUrl'] as String? ?? '';

      debugPrint('🔍 Kakao direct login values:');
      debugPrint('  - uid: $kakaoUid');
      debugPrint('  - email: $kakaoEmail');
      debugPrint('  - nickname: $kakaoNickname');

      if (kakaoUid.isEmpty) {
        throw const AppAuthException('Kakao UID가 비어있습니다.');
      }

      // 2) 백엔드 social-login 요청: Kakao UID + 실제 이메일 사용
      final repo = _ref.read(authRepositoryProvider);

      // 현재 위치 정보 가져오기
      double? latitude;
      double? longitude;
      try {
        final locationState = await _ref.read(
          myLocationNotifierProvider.future,
        );
        if (locationState.isLocationReady) {
          latitude = locationState.position.latitude;
          longitude = locationState.position.longitude;
          debugPrint('✅ Kakao 로그인 위치 정보 확보: 위도 $latitude, 경도 $longitude');
        }
      } catch (e) {
        debugPrint('⚠️ Kakao 로그인 중 위치 정보 가져오기 실패: $e');
      }

      final request = CreateUserRequest(
        uid: kakaoUid, // Kakao UID 직접 사용 (Firebase UID 아님)
        nickname: kakaoNickname,
        email: kakaoEmail, // Kakao에서 받은 실제 이메일 사용
        provider: 'kakao',
        imageUrl: kakaoImageUrl,
        latitude: latitude,
        longitude: longitude,

        // FCM 토큰 및 알림 설정 추가
        deviceToken: PushNotificationHandler.fcmToken,
        reservationAlerts: true,
        promotionAlerts: false,
        recommendationAlerts: true,
        noticeAlerts: true,
      );

      debugPrint('🔍 Backend socialLogin request: ${request.toString()}');

      final response = await repo.socialLogin(model: request);
      if (!response.isSuccess || response.data == null) {
        throw AppAuthException(response.message ?? 'Kakao 소셜 로그인 실패');
      }

      // 3) 전역 사용자 상태 업데이트
      // 🔄 순서 중요: 자녀 정보를 먼저 주입한 후 User 설정 (Router redirect 트리거)
      _ref.read(childProfileNotifierProvider.notifier).setChildren(response.data!.children);
      _ref.read(globalNotifierProvider.notifier).setUser(response.data!.user);

      // 4) 디바이스 토큰 처리 및 최소 대기 시간 보장

      // 디바이스 토큰 처리는 이제 UserNotificationService에서 처리
      // TODO: UserNotificationService로 디바이스 토큰 처리 이전
      debugPrint('🔥 소셜 로그인 성공 - 디바이스 토큰 처리는 UserNotificationService에서 처리');

      debugPrint('✅ Kakao + Firebase(Custom Token) 로그인 완료');
      if (kReleaseMode) print('🔍 [RELEASE] Kakao+Firebase login completed');
      return true;

      // if (userCredential != null && userCredential.user != null) {
      //   debugPrint(
      //     '✅ Firebase Kakao 하이브리드 로그인 성공: ${userCredential.user!.uid}',
      //   );
      //   debugPrint('📧 사용자 이메일: ${userCredential.user!.email}');
      //   return true;
      // } else {
      //   debugPrint('❌ Firebase Kakao 하이브리드 로그인 실패: UserCredential이 null');
      //   return false;
      // }
    } catch (e, stack) {
      debugPrint('❌ Kakao 직접 로그인 오류: $e');
      throw AppAuthException('Kakao 로그인에 실패했습니다', error: e, stackTrace: stack);
    }
  }

  // 애플 로그인 (Firebase 기반)
  Future<bool> signInWithApple() async {
    try {
      debugPrint('🍎 Firebase Apple 로그인 시도...');
      if (kReleaseMode) print('🔍 [RELEASE] Apple login started');

      // 최소 대기 시간을 위한 시작 시간 기록
      final startTime = DateTime.now();

      final userCredential = await _firebaseAuthService.signInWithApple();

      if (userCredential != null && userCredential.user != null) {
        debugPrint('✅ Firebase Apple 로그인 성공: ${userCredential.user!.uid}');
        debugPrint('📧 사용자 이메일: ${userCredential.user!.email}');
        if (kReleaseMode)
          print(
            '🔍 [RELEASE] Apple login success: ${userCredential.user!.uid}',
          );

        // 최소 대기 시간 보장
        final elapsed = DateTime.now().difference(startTime).inMilliseconds;
        const minWaitTime = Duration(milliseconds: 1200); // 최소 1.2초 대기
        final remainingWait = minWaitTime.inMilliseconds - elapsed;

        if (remainingWait > 0) {
          await Future.delayed(Duration(milliseconds: remainingWait));
        }

        if (kReleaseMode) print('🔍 [RELEASE] Apple login completed');
        return true;
      } else {
        debugPrint('❌ Firebase Apple 로그인 실패: UserCredential이 null');
        if (kReleaseMode)
          print('🚨 [RELEASE] Apple login failed: UserCredential null');
        return false;
      }
    } catch (e, stack) {
      debugPrint('❌ Firebase Apple 로그인 오류: $e');
      if (kReleaseMode) print('🚨 [RELEASE] Apple login error: $e');
      throw AppAuthException('Apple 로그인에 실패했습니다', error: e, stackTrace: stack);
    }
  }

  // 심사용 자동 로그인 (Firebase 기반)
  Future<void> signInForReview() async {
    try {
      debugPrint('🔧 Firebase 심사용 계정으로 로그인 시도...');
      final email = RemoteConfigService.instance.testId;
      final password = RemoteConfigService.instance.testPassword;

      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      debugPrint(
        '✅ Firebase 심사용 계정 로그인 ${userCredential.user != null ? "성공" : "실패"}',
      );
      if (userCredential.user != null) {
        debugPrint('📧 심사용 계정 UID: ${userCredential.user!.uid}');
      }
    } catch (e, stack) {
      debugPrint('❌ Firebase 심사용 계정 로그인 오류: $e');
      throw AppAuthException(
        'Review account sign in failed',
        error: e,
        stackTrace: stack,
      );
    }
  }

  // 로그아웃 (Firebase 기반 + Kakao 직접 처리)
  Future<void> signOut() async {
    try {
      debugPrint('🚪 Firebase 로그아웃 시작...');
      await _firebaseAuthService.signOut();
      debugPrint('✅ Firebase 로그아웃 완료');

      // Kakao 로그아웃 별도 처리 (Firebase와 분리)
      try {
        debugPrint('🟡 Kakao 로그아웃 시작...');
        // Kakao 직접 로그아웃 호출
        await _signOutFromKakao();
        debugPrint('✅ Kakao 로그아웃 완료');
      } catch (e) {
        debugPrint('⚠️ Kakao 로그아웃 실패 (사용자가 Kakao로 로그인하지 않았을 수 있음): $e');
      }
    } catch (e, stack) {
      debugPrint('❌ Firebase 로그아웃 실패: $e');
      throw AppAuthException('Sign out failed', error: e, stackTrace: stack);
    }
  }

  /// Kakao 직접 로그아웃 메서드
  Future<void> _signOutFromKakao() async {
    final kakao = KakaoAuthService();
    await kakao.signOut();
    debugPrint('🟡 Kakao 로그아웃 처리 완료');
  }

  /// Kakao accessToken 유효성 검증 및 정리
  ///
  /// Firebase Functions에서 파싱 오류를 방지하기 위해
  /// accessToken의 형식을 검증하고 정리합니다.
  String? _validateAndCleanAccessToken(String token) {
    try {
      // 앞뒤 공백 제거
      final trimmed = token.trim();

      // 빈 토큰 체크
      if (trimmed.isEmpty) {
        debugPrint('❌ accessToken이 비어있음');
        return null;
      }

      // 최소 길이 체크 (Kakao 토큰은 보통 50자 이상)
      if (trimmed.length < 20) {
        debugPrint('❌ accessToken이 너무 짧음: ${trimmed.length}자');
        return null;
      }

      // 허용되지 않는 문자 체크
      final hasInvalidChars =
          trimmed.contains(' ') ||
          trimmed.contains('\n') ||
          trimmed.contains('\t') ||
          trimmed.contains('\r');

      if (hasInvalidChars) {
        debugPrint('⚠️ accessToken에 허용되지 않는 문자(공백/개행) 포함');
        return null;
      }

      // URL 안전 문자만 포함하는지 체크 (Base64URL 형식)
      // Kakao 토큰은 영문자, 숫자, 하이픈(-), 밑줄(_)만 포함해야 함
      final validPattern = RegExp(r'^[A-Za-z0-9_-]+$');
      if (!validPattern.hasMatch(trimmed)) {
        debugPrint('⚠️ accessToken에 허용되지 않는 특수문자 포함');
        debugPrint('🔍 Token: "$trimmed"');
        // 경고는 하지만 일단 통과시킴 (Kakao 토큰 형식이 변경될 수 있음)
      }

      debugPrint('✅ accessToken 검증 통과');
      return trimmed;
    } catch (e) {
      debugPrint('❌ accessToken 검증 중 오류: $e');
      return null;
    }
  }

  /// Get current authenticated user
  /// Currently returns Firebase user - will be extended to support Kakao users
  firebase_auth.User? getCurrentUser() {
    try {
      return _firebaseAuthService.currentUser;
    } catch (e) {
      debugPrint('❌ [Auth] Error getting current user: $e');
      return null;
    }
  }

  /// Check if user is currently authenticated
  /// Currently checks Firebase auth state - will be extended for Kakao auth
  bool isAuthenticated() {
    try {
      return _firebaseAuthService.isAuthenticated;
    } catch (e) {
      debugPrint('❌ [Auth] Error checking authentication state: $e');
      return false;
    }
  }

  // Firebase ID 토큰 리프레시
  Future<String?> refreshIdToken() async {
    try {
      debugPrint('🔄 Firebase ID 토큰 리프레시 시작...');
      final token = await _firebaseAuthService.getIdToken(forceRefresh: true);
      if (token != null) {
        debugPrint('✅ Firebase ID 토큰 리프레시 성공');
      } else {
        debugPrint('❌ Firebase ID 토큰 리프레시 실패: token이 null');
      }
      return token;
    } catch (e, stack) {
      debugPrint('❌ Firebase ID 토큰 리프레시 오류: $e');
      throw AppAuthException(
        'Failed to refresh ID token',
        error: e,
        stackTrace: stack,
      );
    }
  }

  // Firebase ID 토큰 관리
  Future<String?> getAccessToken() async {
    try {
      debugPrint('🔑 Firebase ID 토큰 요청...');

      final user = _firebaseAuthService.currentUser;
      if (user == null) {
        debugPrint('⚠️ 인증되지 않은 사용자');
        return null;
      }

      // Firebase에서는 자동으로 토큰 만료 시간을 관리하므로 강제 리프레시 필요 없음
      final token = await _firebaseAuthService.getIdToken(forceRefresh: false);

      if (token != null) {
        debugPrint('✅ Firebase ID 토큰 획득 성공');
      } else {
        debugPrint('❌ Firebase ID 토큰 획득 실패');
      }

      return token;
    } catch (e, stack) {
      debugPrint('❌ Firebase ID 토큰 획득 오류: $e');
      throw AppAuthException(
        'Failed to get ID token',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Generate Authorization headers for API requests
  /// Currently uses Firebase token - will be extended for Kakao authentication
  Future<Map<String, String>> getAuthHeaders() async {
    try {
      final token = await getAccessToken();
      if (token == null) {
        debugPrint('❌ Firebase ID 토큰이 없어 인증 헤더 생성 실패');
        throw const AppAuthException('No Firebase ID token available');
      }
      debugPrint('✅ Firebase ID 토큰으로 인증 헤더 생성');
      return {'Authorization': 'Bearer $token'};
    } catch (e, stack) {
      debugPrint('❌ [Auth] Error generating auth headers: $e');
      throw AppAuthException(
        'Failed to generate auth headers',
        error: e,
        stackTrace: stack,
      );
    }
  }

  // 자동 로그인 체크 (Firebase 기반)
  Future<bool> checkAutoLogin() async {
    try {
      debugPrint('🔄 Firebase 자동 로그인 체크...');

      final user = _firebaseAuthService.currentUser;
      if (user == null) {
        debugPrint('❌ 인증된 사용자가 없음');
        return false;
      }

      // Firebase에서 ID 토큰 획듍 시도로 인증 상태 확인
      try {
        final token = await _firebaseAuthService.getIdToken(
          forceRefresh: false,
        );
        final isValid = token != null;

        debugPrint(
          isValid ? '✅ Firebase 자동 로그인 성공' : '❌ Firebase 자동 로그인 실패: 토큰 없음',
        );

        return isValid;
      } catch (e) {
        debugPrint('❌ Firebase ID 토큰 검증 실패: $e');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Firebase 자동 로그인 체크 오류: $e');
      return false;
    }
  }

  Future<bool> deleteUser() async {
    try {
      final global = _ref.read(globalNotifierProvider.notifier).user;
      if (global == null) {
        debugPrint('사용자 정보가 없어 Firebase Auth 사용자 삭제를 건너뜁니다.');
        return false;
      }

      try {
        debugPrint('Firebase Functions를 통한 사용자 삭제 시작: ${global.uid}');

        // Firebase Functions 호출 (기존 Supabase Functions 대체)
        final callable = FirebaseFunctions.instance.httpsCallable('deleteUser');

        final result = await callable.call({
          'userId': global.uid, // 현재 사용자 UID 전달
        });

        // 응답 데이터 확인
        final data = result.data as Map<String, dynamic>?;
        if (data?['success'] == true) {
          debugPrint('Firebase 사용자 삭제 완료: ${data?['message']}');
          debugPrint('삭제된 사용자 ID: ${data?['deletedUserId']}');
          debugPrint('실행 시간: ${data?['executionTime']}ms');
          return true;
        } else {
          debugPrint(
            'Firebase 사용자 삭제 실패: ${data?['message'] ?? 'Unknown error'}',
          );
          return false;
        }
      } on FirebaseFunctionsException catch (e) {
        debugPrint('Firebase Functions 오류: ${e.code} - ${e.message}');

        // Firebase Functions 에러 코드별 처리
        switch (e.code) {
          case 'unauthenticated':
            debugPrint('인증 오류: 로그인 상태를 확인해주세요.');
            break;
          case 'permission-denied':
            debugPrint('권한 오류: 본인의 계정만 삭제할 수 있습니다.');
            break;
          case 'not-found':
            debugPrint('사용자 찾을 수 없음: 이미 삭제된 계정일 수 있습니다.');
            // 사용자가 이미 삭제된 경우 성공으로 처리
            return true;
          case 'invalid-argument':
            debugPrint('잘못된 요청: 사용자 ID가 올바르지 않습니다.');
            break;
          case 'internal':
            debugPrint('서버 오류: Firebase 내부 오류가 발생했습니다.');
            break;
          default:
            debugPrint('알 수 없는 Firebase Functions 오류: ${e.code}');
        }

        return false;
      } catch (e) {
        debugPrint('Firebase Functions 호출 중 예상치 못한 오류: $e');
        // Firebase Functions 호출 실패해도 계속 진행
        return false;
      }
    } catch (e) {
      debugPrint('deleteUser 메서드 실행 중 예상치 못한 오류: $e');
      return false;
    }
  }

  /// 소셜 로그인 후 자녀 정보 확인 및 필요시 입력 요청
  ///
  /// 자녀 정보가 등록되지 않은 경우 true를 반환하여
  /// 호출하는 곳에서 자녀 정보 입력 화면을 표시하도록 함
  Future<bool> checkNeedsChildInput() async {
    try {
      final global = _ref.read(globalNotifierProvider.notifier).user;
      if (global == null) {
        debugPrint('⚠️ 전역 사용자 정보가 없어 자녀 정보 확인을 건너뜁니다.');
        return false;
      }

      debugPrint('👶 사용자 ${global.uid}의 자녀 정보 확인 중...');

      // 자녀 프로필 직접 읽기 (이미 로그인 시 주입됨)
      final childProfiles = _ref.read(childProfileNotifierProvider);

      final needsChildInput = childProfiles.isEmpty;
      if (needsChildInput) {
        debugPrint('📋 자녀 정보가 등록되지 않음. 입력 필요');
      } else {
        debugPrint('✅ 자녀 정보 ${childProfiles.length}명 등록됨');
      }
      return needsChildInput;
    } catch (e, _) {
      debugPrint('❌ 자녀 정보 확인 중 예상치 못한 오류: $e');
      return false;
    }
  }

  /// 디버그용: accessToken 검증 테스트
  /// 개발 중에만 사용하는 메서드
  void debugTestAccessTokenValidation() {
    if (!kDebugMode) return;

    // 문제가 발생한 실제 토큰으로 테스트
    const problematicToken =
        'MCDeE-AGWF-X6l0kuabcd2kauh2YQL0bAAAAAQoNFKMAAAGZSL4vS8YNwJ_muSR4';

    debugPrint('🧪 [DEBUG] AccessToken 검증 테스트 시작');
    debugPrint('🔍 테스트 토큰: "$problematicToken"');

    final result = _validateAndCleanAccessToken(problematicToken);
    if (result != null) {
      debugPrint('✅ 토큰 검증 성공');
      debugPrint('🔍 정리된 토큰: "$result"');
      debugPrint('🔍 길이: ${result.length}자');
    } else {
      debugPrint('❌ 토큰 검증 실패');
    }
  }
}
