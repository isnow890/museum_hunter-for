part of 'app_theme.dart';

@immutable
class AppColor {
  const AppColor({
    // 핵심 UI 색상 (Material Design 표준 유지)
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.tertiary,
    required this.onTertiary,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.error,
    required this.onError,
    required this.fail,

    // 텍스트 색상 (세분화)
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,

    // 특정 역할의 회색 계열 색상 및 비활성화 상태
    required this.borderColor,
    required this.cardBackground,
    required this.disabledText,
    required this.disabledBackground,
    required this.onDisabledBackground,
    required this.divider,

    // 상태 및 기타 컴포넌트 색상
    required this.hintText,
    required this.hintBackground,
    required this.onHintBackground,
    required this.success,
    required this.warning,
    required this.star,
    required this.blue,

    // 색상 변형 (역할이 아닌 명암을 나타낼 경우)
    required this.primaryLight,
    required this.secondaryLight,
    required this.subtextLight,

    // 그레이스케일 전용 색상 (Primary 대신 사용)
    required this.accentBlack,
    required this.accentGray,
    required this.accentLightGray,

    // 스켈레톤 로딩 색상
    required this.skeletonBase,
    required this.skeletonHighlight,
  });

  // 핵심 UI
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color tertiary;
  final Color onTertiary;
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color onSurface;
  final Color error;
  final Color onError;
  final Color fail;

  // 텍스트
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  // 특정 역할의 회색 계열 및 비활성화
  final Color borderColor;
  final Color cardBackground;
  final Color disabledText;
  final Color disabledBackground;
  final Color onDisabledBackground;
  final Color divider;

  // 상태 및 기타
  final Color hintText;
  final Color hintBackground;
  final Color onHintBackground;
  final Color success;
  final Color warning;
  final Color star;
  final Color blue;

  // 색상 변형
  final Color primaryLight;
  final Color secondaryLight;
  final Color subtextLight;

  // 그레이스케일 전용
  final Color accentBlack;
  final Color accentGray;
  final Color accentLightGray;

  // 스켈레톤 로딩
  final Color skeletonBase;
  final Color skeletonHighlight;
}
