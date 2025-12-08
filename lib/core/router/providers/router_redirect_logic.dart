import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/screens/login_screen.dart';
import '../../../features/common/screens/splash_screen.dart';
import '../../../features/common/onboarding/screens/onboarding_screen.dart';
import 'navigation_state_provider.dart';
import 'notification_route_provider.dart';

/// 라우터 리다이렉트 로직을 담당하는 클래스입니다.
class RouterRedirectLogic {
  /// 주어진 라우트 이름 앞에 슬래시('/')를 추가하여 완전한 경로 문자열을 반환하는 헬퍼 함수입니다.
  static String withSlash(String routeName) => '/$routeName';

  /// 인증이 필요한 보호된 라우트 목록입니다.
  static const List<String> _protectedRoutes = [
    '/my_page',
    '/notification',
    '/favorite',
  ];

  /// 주어진 경로가 보호된 라우트인지 확인합니다.
  static bool _isProtectedRoute(String location) {
    return _protectedRoutes.any((route) => location.startsWith(route));
  }

  static String? redirect({
    required BuildContext context,
    required GoRouterState state,
    required bool authState,
    required bool isSplashCompleted,
    required bool hasPermissionData,
    required bool isPermissionLoading,
    required bool logoutState,
    required AsyncValue<bool> isFirstLaunchAsync,
    required String? notificationRoute,
    required NavigationState navigationStateNotifier,
    required NotificationRoute notificationRouteNotifier,
  }) {
    final location = state.uri.toString();

    debugPrint('🔄 [ROUTER] Redirect check for: $location');

    // [조건 0] 비로그인 + 스플래시 미완료 -> 스플래시로 강제 이동
    // (isFirstLaunchAsync.when 이전에 체크하던 로직)
    if (!authState &&
        !isSplashCompleted &&
        location != withSlash(SplashScreen.routeName)) {
      debugPrint('   ✋ [조건 0] 비로그인 + 스플래시 미완료 -> /splash');
      return withSlash(SplashScreen.routeName);
    }

    // 1. 첫 실행 여부 데이터 로딩 중/에러 처리
    if (isFirstLaunchAsync.isLoading || isFirstLaunchAsync.hasError) {
      if (location == withSlash(SplashScreen.routeName) ||
          location.startsWith(withSlash(OnboardingScreen.routeName))) {
        return null;
      }
      return withSlash(SplashScreen.routeName);
    }

    final isFirstLaunch = isFirstLaunchAsync.value ?? false;

    // [조건 1-1] 첫 실행이고 온보딩 화면이 아닌 경우 -> 온보딩으로 이동
    // 단, 스플래시 화면인 경우는 제외 (스플래시 완료 후 이동)
    if (isFirstLaunch &&
        !location.startsWith(withSlash(OnboardingScreen.routeName)) &&
        location != withSlash(SplashScreen.routeName)) {
      debugPrint('   ✋ [조건 1-1] 첫 실행 -> /onboarding');
      return '/${OnboardingScreen.routeName}?showPermissionDialog=true';
    }

    // [조건 1-2] 이미 온보딩 화면에 있다면 유지
    if (location.startsWith(withSlash(OnboardingScreen.routeName))) {
      debugPrint('   ✅ [조건 1-2] 온보딩 화면 유지');
      return null;
    }

    // [조건 1-3] 로그아웃 상태 -> 로그인 화면으로 이동
    if (logoutState) {
      debugPrint('   ✋ [조건 1-3] 로그아웃 상태 -> /login');
      navigationStateNotifier.clearIntendedDestination();
      return withSlash(LoginScreen.routeName);
    }

    // [조건 1-4a] 권한 새로고침 중이고 스플래시 완료됨 -> 현재 위치 유지
    if (isPermissionLoading && isSplashCompleted) {
      debugPrint('   ✅ [조건 1-4a] 권한 새로고침 중 -> 현재 위치 유지');
      return null;
    }

    // [조건 1-4b] 스플래시 미완료 또는 권한 데이터 없음 -> 스플래시로 이동
    // (첫 실행이 아닌 경우에만 적용)
    if (!hasPermissionData || (!isSplashCompleted && !isFirstLaunch)) {
      if (location == withSlash(SplashScreen.routeName)) {
        debugPrint('   ✅ [조건 1-4b] 이미 스플래시 화면 -> 유지');
        return null;
      }
      debugPrint('   ✋ [조건 1-4b] 스플래시 미완료 또는 권한 미로드 -> /splash');
      return withSlash(SplashScreen.routeName);
    }

    // [조건 1-6] 비로그인 + 보호된 라우트 -> 로그인 화면으로 이동
    if (!authState) {
      if (_isProtectedRoute(location) &&
          location != withSlash(LoginScreen.routeName)) {
        debugPrint('   ✋ [조건 1-6] 비로그인 + 보호된 라우트 -> /login');
        navigationStateNotifier.storeIntendedDestination(
          location,
          state.uri.queryParameters,
        );
        return withSlash(LoginScreen.routeName);
      }
    }

    // [조건 1-8] 로그인 + 스플래시 미완료 -> 스플래시로 이동
    if (authState &&
        !isSplashCompleted &&
        location != withSlash(SplashScreen.routeName)) {
      debugPrint('   ✋ [조건 1-8] 로그인 + 스플래시 미완료 -> /splash');
      return withSlash(SplashScreen.routeName);
    }

    // [조건 1-9] 로그인 화면에서 왔다면 -> 다음 목적지로 이동
    if (authState && location == withSlash(LoginScreen.routeName)) {
      debugPrint('   ✋ [조건 1-9] 로그인 완료 후 라우팅 시작');
      return _resolvePostLoginDestination(
        notificationRoute: notificationRoute,
        navigationStateNotifier: navigationStateNotifier,
        notificationRouteNotifier: notificationRouteNotifier,
      );
    }

    // [조건 1-10] 비로그인 + 스플래시 완료 + 현재 스플래시 -> 홈으로 이동
    if (!authState &&
        isSplashCompleted &&
        location == withSlash(SplashScreen.routeName)) {
      debugPrint('   ✋ [조건 1-10] 비로그인 + 스플래시 완료 -> 홈으로 리다이렉트');
      return '/';
    }

    // [조건 1-11] 로그인 + 스플래시 완료 + 현재 스플래시 -> 홈으로 이동
    if (authState &&
        isSplashCompleted &&
        location == withSlash(SplashScreen.routeName)) {
      debugPrint('   ✋ [조건 1-11] 로그인 상태 + 스플래시 완료 -> 홈으로 리다이렉트');
      return '/';
    }

    return null;
  }

  /// 로그인 완료 후 리다이렉션할 경로를 결정합니다.
  static String _resolvePostLoginDestination({
    required String? notificationRoute,
    required NavigationState navigationStateNotifier,
    required NotificationRoute notificationRouteNotifier,
  }) {
    // 알림을 통해 앱이 실행된 경우, 해당 알림 라우트로 우선 처리합니다.
    if (notificationRoute != null) {
      debugPrint('      -> 알림 라우트 우선: $notificationRoute');
      notificationRouteNotifier.clearRoute();
      return notificationRoute;
    }

    // 이전에 저장된 의도된 목적지로 이동하거나 홈으로 이동
    final intendedDestination = navigationStateNotifier
        .consumeIntendedDestination();
    debugPrint('      -> Intended destination: $intendedDestination');
    final finalDestination = intendedDestination ?? '/';
    debugPrint('      -> 최종 목적지: $finalDestination');
    return finalDestination;
  }
}
