import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/providers/logout_provider.dart';
import '../../../features/common/providers/splash_provider.dart';
import '../../../features/common/screens/splash_screen.dart';
import '../../../features/common/onboarding/screens/onboarding_screen.dart';
import '../../../features/common/onboarding/providers/onboarding_provider.dart';
import '../../services/permission/permission_notifier_provider.dart';
import '../routes/base_routes.dart';
import '../../../features/auth/providers/global_notifier_provider.dart';
import 'navigation_state_provider.dart';
import 'notification_route_provider.dart';
import '../../services/analytics/analytics_route_observer.dart';
import 'router_redirect_logic.dart';

/// 앱의 최상위 내비게이터 상태를 관리하기 위한 글로벌 키입니다.
///
/// `GoRouter`의 `navigatorKey`로 사용되어 앱 전체의 내비게이션 스택을 제어하고
/// 특정 상황에서 내비게이터에 직접 접근할 수 있도록 합니다.
final rootNavigatorKey = GlobalKey<NavigatorState>();

/// 페이지 전환 시 페이드 애니메이션을 적용하는 커스텀 페이지 빌더 함수입니다.
///
/// `GoRouter`의 `CustomTransitionPage`와 함께 사용되어
/// 부드러운 화면 전환 효과를 제공합니다.
CustomTransitionPage<dynamic> buildPageWithFadeTransition({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<dynamic>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}

/// 앱의 전체 라우팅 로직을 정의하는 `GoRouter` 인스턴스를 제공하는 프로바이더입니다.
///
/// 이 프로바이더는 사용자의 인증 상태, 온보딩 완료 여부, 스플래시 화면 상태,
/// 권한 상태, 알림 라우트 등 다양한 앱 상태를 구독하여 적절한 라우팅 결정을 내립니다.
/// `redirect` 로직을 통해 복잡한 내비게이션 흐름(예: 로그인 필요, 온보딩 강제)을 처리합니다.
final routerProvider = Provider<GoRouter>((ref) {
  // 전역 사용자 상태(로그인 여부, 사용자 정보)만 구독합니다.
  // 인증 상태는 AuthNotifier가 내부적으로 관리하고 globalState로 최종 결과를 제공합니다.
  // authNotifierProvider는 watch하지 않음 - isLoading이 너무 자주 변경되어 불필요한 rebuild 유발
  final globalState = ref.watch(globalNotifierProvider);
  final authState = globalState != null; // globalState 존재 여부로 인증 상태 판단
  // 로그아웃 상태를 구독합니다.
  final logoutState = ref.watch(logoutProvider);
  // 의도된 목적지(intended destination)를 저장하고 관리하는 내비게이션 상태 노티파이어입니다.
  final navigationStateNotifier = ref.read(navigationStateProvider.notifier);
  // 스플래시 화면 표시 완료 상태를 구독합니다.
  final isSplashCompleted = ref.watch(splashCompletedProvider);
  // 앱 권한 상태를 구독합니다. (권한이 초기화되었는지 확인)
  // 개별 권한 변경으로 인한 불필요한 라우터 재빌드를 방지하기 위해
  // select를 사용하여 hasValue와 isLoading만 watch합니다.
  final hasPermissionData = ref.watch(
    permissionNotifierProvider.select((state) => state.hasValue),
  );
  final isPermissionLoading = ref.watch(
    permissionNotifierProvider.select((state) => state.isLoading),
  );
  // 앱의 첫 실행 상태를 비동기적으로 구독합니다.
  final isFirstLaunchAsync = ref.watch(isFirstLaunchProvider);
  // 푸시 알림을 통해 앱이 실행되었을 때의 라우트 정보를 구독합니다.
  final notificationRoute = ref.watch(notificationRouteProvider);

  return GoRouter(
    /// 앱의 최상위 내비게이터에 연결할 글로벌 키입니다.
    navigatorKey: rootNavigatorKey,

    /// 초기 위치는 홈으로 두고, 스플래시/온보딩 진입은 아래 redirect 로직으로만 처리합니다.
    initialLocation: '/',
    // debugLogDiagnostics: true, // 디버그 시 라우팅 진단 로그를 활성화합니다.

    /// 라우팅이 발생하기 전에 경로를 재지정(redirect)하는 로직을 정의합니다.
    observers: [AnalyticsRouteObserver(ref)],
    redirect: (context, state) {
      try {
        return RouterRedirectLogic.redirect(
          context: context,
          state: state,
          authState: authState,
          isSplashCompleted: isSplashCompleted,
          hasPermissionData: hasPermissionData,
          isPermissionLoading: isPermissionLoading,
          logoutState: logoutState,
          isFirstLaunchAsync: isFirstLaunchAsync,
          notificationRoute: notificationRoute,
          navigationStateNotifier: navigationStateNotifier,
          notificationRouteNotifier: ref.read(
            notificationRouteProvider.notifier,
          ),
        );
      } catch (e, stackTrace) {
        // 라우팅 중 예외 발생 시 안전하게 스플래시 화면으로 이동
        debugPrint('❌ [ROUTER] Router redirect error: $e');
        debugPrint('❌ [ROUTER] Stack trace: $stackTrace');
        FirebaseCrashlytics.instance.recordError(e, stackTrace);

        // 이미 스플래시나 온보딩 화면에 있으면 그대로 유지 (무한 루프 방지)
        final location = state.uri.toString();
        if (location == RouterRedirectLogic.withSlash(SplashScreen.routeName) ||
            location.startsWith(
              RouterRedirectLogic.withSlash(OnboardingScreen.routeName),
            )) {
          debugPrint('   ✅ [Catch] 이미 스플래시/온보딩 화면 -> 유지');
          return null;
        }
        return RouterRedirectLogic.withSlash(SplashScreen.routeName);
      }
    },

    /// 앱의 모든 라우트 정의를 포함하는 리스트입니다.
    routes: baseRoutes,
  );
});
