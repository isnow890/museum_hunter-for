// ignore_for_file: avoid_passing_build_context_to_providers, avoid_build_context_in_providers
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart' as kakao;

import '../../../core/auth/firebase_auth_service.dart';
import '../../../core/exceptions/app_exception.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../../core/services/notification/push_notification_handler.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../common/providers/splash_provider.dart';
import '../../favorites/providers/favorite_notifier_provider.dart';
import '../../finder/providers/search_history_provider.dart';
import '../../home/providers/dashboard_recommendation_provider.dart';
import '../../mypage/providers/child_profile_provider.dart';
import '../../mypage/models/child_profile.dart';
import '../../notifications/providers/notification_settings_provider.dart';
import '../../notifications/services/user_notification_service.dart';
import '../../visited/providers/visited_places_provider.dart';
import '../models/auth.dart';
import '../repositories/auth_repository.dart';
import '../services/auth_service.dart' as app_auth;
import 'child_registration_check_provider.dart';
import 'global_notifier_provider.dart';

part 'auth_notifier_provider.g.dart';
part 'auth_notifier_provider_firebase.dart';
part 'auth_notifier_provider_kakao.dart';
part 'auth_notifier_provider_child.dart';

@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier {
  late final FirebaseAuthService _firebaseAuthService;
  StreamSubscription<firebase_auth.User?>? _authStateSubscription;

  bool _isCheckingChildInfo = false;
  String? _lastProcessedUid;
  bool _isProcessingLogin = false;

  @override
  FutureOr<bool> build() async {
    debugPrint('🔐 [AUTH] AuthNotifier.build() 시작');
    _firebaseAuthService = FirebaseAuthService();

    ref.onDispose(() {
      _authStateSubscription?.cancel();
    });

    // 초기 상태는 null (로딩 중)
    _onFirebaseAuthStateChanged();

    try {
      final results = await Future.wait([
        _checkKakaoTokenValidity(),
        _checkCurrentFirebaseUser(),
      ]);

      final isKakaoLoggedIn = results[0];
      final hasValidFirebaseUser = results[1];

      if (isKakaoLoggedIn) {
        final globalUser = ref.read(globalNotifierProvider);
        if (globalUser != null && globalUser.provider == 'kakao') {
          debugPrint(
            '🔐 [AUTH] AuthNotifier.build() 완료: true (Kakao - globalUser 존재)',
          );
          // 앱 재시작 시 자녀 프로필 정보 확인
          final app_auth.AuthService appAuth = app_auth.AuthService(ref);
          await _checkChildInfoAfterLogin(appAuth, globalUser.uid);
          return true;
        } else {
          final kakaoRestored = await _restoreKakaoUserState();
          if (kakaoRestored) {
            debugPrint('🔐 [AUTH] AuthNotifier.build() 완료: true (Kakao 복원 성공)');
            // _restoreKakaoUserState 내부에서 이미 _checkChildInfoAfterLogin 호출됨
            return true;
          }
        }
      } else {
        final globalUser = ref.read(globalNotifierProvider);
        if (globalUser != null && globalUser.provider == 'kakao') {
          ref.read(globalNotifierProvider.notifier).clearUser();
        }
      }

      final globalUser = ref.read(globalNotifierProvider);
      if (globalUser != null && globalUser.provider != 'kakao') {
        final isFirebaseValid = await _checkFirebaseAuthValidity();
        if (isFirebaseValid) {
          debugPrint('🔐 [AUTH] AuthNotifier.build() 완료: true (Firebase 유효)');
          // 앱 재시작 시 자녀 프로필 정보 확인
          final app_auth.AuthService appAuth = app_auth.AuthService(ref);
          await _checkChildInfoAfterLogin(appAuth, globalUser.uid);
          return true;
        } else {
          ref.read(globalNotifierProvider.notifier).clearUser();
        }
      }

      if (hasValidFirebaseUser) {
        final currentUser = _firebaseAuthService.currentUser;
        if (currentUser != null) {
          if (_isProcessingLogin || _lastProcessedUid == currentUser.uid) {
            return true;
          }
          await _firebaseLogin(user: currentUser);
          debugPrint('🔐 [AUTH] AuthNotifier.build() 완료: true (로그인)');
          return true;
        }
      }

      debugPrint('🔐 [AUTH] AuthNotifier.build() 완료: false (로그아웃)');
      return false;
    } catch (e) {
      debugPrint('🔐 [AUTH] AuthNotifier.build() 에러: $e');
      return false;
    }
  }

  Future<void> _finalizeLogin({
    required User user,
    required List<ChildProfile> children,
    required String provider,
  }) async {
    debugPrint('🔐 [AUTH] _finalizeLogin 시작 ($provider)');

    // 1. 자녀 정보 주입
    // 순서 중요: 이전 계정 자녀 정보 제거 후 새 계정 자녀 정보 주입
    ref.read(childProfileNotifierProvider.notifier).reset();
    ref.read(childProfileNotifierProvider.notifier).setChildren(children);
    debugPrint('✅ [LOGIN] 자녀 데이터 주입 완료: ${children.length}명');

    // 2. 자녀 등록 플래그 설정
    if (children.isEmpty) {
      debugPrint('📋 [LOGIN] 자녀 정보가 없습니다. 자녀 등록 플래그 설정');
      ref
          .read(childRegistrationCheckNotifierProvider.notifier)
          .setNeedsChildRegistrationDialog();
    } else {
      debugPrint('✅ [LOGIN] 자녀 정보가 있습니다. 등록 플래그 제거');
      ref
          .read(childRegistrationCheckNotifierProvider.notifier)
          .clearChildRegistrationDialog();
    }

    // 3. 사용자 정보 설정 (Router redirect 트리거)
    // 이 작업이 수행되면 Router가 반응하여 화면을 전환할 수 있음
    ref.read(globalNotifierProvider.notifier).setUser(user);

    // 4. FCM 토큰 동기화
    try {
      if (PushNotificationHandler.fcmToken != null) {
        debugPrint('🔄 $provider 로그인 후 FCM 토큰 동기화 시작');
        await ref
            .read(userNotificationServiceProvider.notifier)
            .syncDeviceTokenIfNeeded();
      }
    } catch (e) {
      debugPrint('⚠️ $provider 로그인 후 FCM 토큰 동기화 실패: $e');
    }

    // 5. 사용자 데이터 새로고침
    try {
      debugPrint('🔄 로그인 후 방문 기록 새로고침 시작');
      await ref.read(visitedPlacesProvider.notifier).refresh();
      debugPrint('🔄 로그인 후 즐겨찾기 초기화');
      ref.invalidate(favoriteListProvider);
    } catch (e) {
      debugPrint('⚠️ 로그인 후 데이터 새로고침 실패: $e');
    }

    // 6. 자녀 정보 추가 확인 (앱 실행 로직과 통일)
    final app_auth.AuthService appAuth = app_auth.AuthService(ref);
    await _checkChildInfoAfterLogin(appAuth, user.uid);
  }
}
