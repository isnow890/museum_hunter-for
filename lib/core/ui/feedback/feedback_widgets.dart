import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toastification/toastification.dart';

import '../../theme/theme_provider.dart';
import '../buttons/common/button.dart';
import './app_loading_indicator.dart';
import '../../exceptions/app_exception.dart';
import '../../router/providers/route_provider.dart';

// ============================================================================
// 에러 관련 위젯들
// ============================================================================

/// 커스텀 에러 위젯
class CustomErrorWidget extends ConsumerWidget {
  // 변경: 메서드 파라미터와 일관되게 Object?로 정의
  final Object? error;
  final StackTrace? stackTrace;
  final void Function()? onPressed;

  const CustomErrorWidget(
    this.error,
    this.stackTrace, {
    super.key,
    this.onPressed,
  });

  // 변경: 동적 타입 제거 → Object?로 수용
  String _getErrorMessage(Object? error) {
    debugPrint('error: $error');
    if (error is AppException) return error.message;
    return '알 수 없는 오류가 발생했습니다.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 개발 모드에서만 상세 에러 로그 출력
    if (kDebugMode && error != null) {
      debugPrint('[CustomErrorWidget] 에러: $error');
      if (stackTrace != null) {
        debugPrint('[CustomErrorWidget] 스택트레이스:\n$stackTrace');
      }
    }

    final theme = ref.watch(themeServiceProvider);
    return Container(
      padding: EdgeInsets.all(theme.spacing.medium),
      constraints: const BoxConstraints(minHeight: 200),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: theme.spacing.small),
            Text(
              _getErrorMessage(error),
              style: theme.typo.subtitle2,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: theme.spacing.small),
            if (onPressed != null) Button(text: '다시 시도', onPressed: onPressed),
          ],
        ),
      ),
    );
  }
}

/// AppException 기반 에러 메시지를 Toast로 안내하는 함수
void showAppError(BuildContext context, Object error) {
  final message = error is AppException ? error.message : '알 수 없는 오류가 발생했습니다.';
  showToastMessage(context, message);
}

/// 일반 메시지를 Toast로 표시하는 함수 (Toastification 사용으로 정확한 위치 제어)
void showToastMessage(BuildContext context, String message) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  // 명확한 색상 설정으로 가독성 보장
  final bg = isDark
      ? Colors.white.withValues(alpha: 0.9) // 다크 모드: 밝은 배경
      : Colors.black.withValues(alpha: 0.8); // 라이트 모드: 어두운 배경
  final fg = isDark
      ? Colors.black87 // 다크 모드: 어두운 글씨
      : Colors.white; // 라이트 모드: 밝은 글씨

  // 이미 표시 중인 토스트가 있다면 닫아서 위로 누적되지 않도록 처리
  try {
    toastification.dismissAll();
  } catch (_) {}

  toastification.show(
    context: context,
    title: Text(
      message,
      style: TextStyle(
        color: fg,
        fontSize: 14.0,
        fontFamily: 'Pretendard',
        fontWeight: FontWeight.w400,
      ),
      textAlign: TextAlign.center,
    ),
    type: ToastificationType.info,
    style: ToastificationStyle.simple,
    alignment: Alignment.bottomCenter,
    direction: TextDirection.ltr,
    animationDuration: const Duration(milliseconds: 320),
    // 페이드 인/아웃만 적용 (슬라이드 제거)
    animationBuilder: (context, animation, alignment, child) =>
        FadeTransition(opacity: animation, child: child),
    autoCloseDuration: const Duration(seconds: 2),
    margin: const EdgeInsets.fromLTRB(20, 0, 20, 150), // 정확히 200px 위로
    backgroundColor: bg,
    foregroundColor: fg,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    borderRadius: BorderRadius.circular(8),
    // 보더 제거를 위해 BoxDecoration에서 처리됨
    showIcon: false,
    showProgressBar: false,
    dragToClose: true,
    pauseOnHover: false,
    applyBlurEffect: false,
  );
}

/// Context 없이 사용할 수 있는 Toast 함수 (Provider 등에서 사용)
void showToast(String message) {
  final ctx = rootNavigatorKey.currentContext;
  if (ctx != null) {
    showToastMessage(ctx, message);
  } else {
    // 컨텍스트가 아직 준비되지 않은 경우는 무시 (혹은 로그)
    debugPrint('showToast: No Navigator context available to show toast.');
  }
}

// ============================================================================
// 공통 에러 처리 함수들
// ============================================================================

/// 즐겨찾기 처리 중 오류 토스트
void showFavoriteError(BuildContext context) {
  showToastMessage(context, '즐겨찾기 처리 중 오류가 발생했습니다');
}

/// 방문 기록 처리 중 오류 토스트
void showVisitedError(BuildContext context) {
  showToastMessage(context, '방문 기록 처리 중 오류가 발생했습니다');
}

/// 알림 처리 중 오류 토스트
void showNotificationError(BuildContext context) {
  showToastMessage(context, '알림 처리 중 오류가 발생했습니다');
}

/// 로그아웃 중 오류 토스트
void showLogoutError(BuildContext context) {
  showToastMessage(context, '로그아웃 중 오류가 발생했습니다');
}

/// 회원 탈퇴 중 오류 토스트
void showDeleteUserError(BuildContext context, Object error) {
  showToastMessage(context, '회원 탈퇴 중 오류가 발생했습니다: $error');
}

/// 안전한 컨텍스트 체크와 함께 에러 토스트를 표시하는 헬퍼 함수
void showErrorSafely(BuildContext? context, String message) {
  if (context != null && context.mounted) {
    showToastMessage(context, message);
  }
}

// ============================================================================
// 데이터 없음 관련 위젯들
// ============================================================================

/// 데이터 없음 표시 위젯
class CustomNoDataFoundWidget extends ConsumerWidget {
  final String title;

  const CustomNoDataFoundWidget({super.key, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Column(
      children: [
        SizedBox(height: theme.spacing.large),
        Center(
          child: Text(
            title,
            style: theme.typo.subtitle1.copyWith(
              color: theme.color.disabledText,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 로딩 오버레이 위젯들
// ============================================================================

/// 간단한 로딩 오버레이 (배경 없이)
class LoadingOverlay extends ConsumerWidget {
  final bool isVisible;
  final String? message;
  final Widget? child;

  const LoadingOverlay({
    super.key,
    required this.isVisible,
    this.message,
    this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Stack(
      children: [
        if (child != null) child!,
        if (isVisible)
          Positioned.fill(
            child: Container(
              color: Colors.transparent,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.brightness == Brightness.dark
                        ? theme.color.cardBackground
                        : theme.color.onSurface,
                    borderRadius: theme.shape.md,
                    boxShadow: [
                      BoxShadow(
                        color: theme.color.textPrimary.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: AppLoadingIndicator(
                          type: AppLoadingType.minimal,
                          size: 24,
                          color: theme.color.primary,
                        ),
                      ),
                      if (message != null) ...[
                        SizedBox(height: theme.spacing.small),
                        Text(
                          message!,
                          style: theme.typo.body2.copyWith(
                            color: theme.color.textPrimary,
                            fontWeight: theme.typo.semiBold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Context 없이 사용할 수 있는 전역 로딩 오버레이 표시 함수
void showGlobalLoading({String? message}) {
  final ctx = rootNavigatorKey.currentContext;
  if (ctx != null) {
    showDialog(
      context: ctx,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (context) => PopScope(
        canPop: false,
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]?.withValues(alpha: 0.9)
                    : Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).primaryColor,
                      ),
                      strokeWidth: 2.5,
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      message,
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Pretendard',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 전역 로딩 오버레이 숨기기 함수
void hideGlobalLoading() {
  final ctx = rootNavigatorKey.currentContext;
  if (ctx != null && Navigator.canPop(ctx)) {
    Navigator.pop(ctx);
  }
}

// ============================================================================
// 스켈레톤 로딩 위젯들
// ============================================================================

// Skeleton 위젯은 Skeletonizer 패키지로 통합되었습니다.
// import 'package:skeletonizer/skeletonizer.dart'를 사용하세요.
