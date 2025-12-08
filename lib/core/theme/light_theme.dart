import 'package:flutter/material.dart';

import 'foundation/app_spacing.dart';
import 'foundation/app_shape.dart';
import 'foundation/app_theme.dart';
import 'res/palette.dart';
import 'res/typo.dart';

class LightTheme implements AppTheme {
  @override
  Brightness brightness = Brightness.light;

  @override
  AppColor color = AppColor(
    primary: Palette.primary, // Deep Indigo (#3F51B5)
    onPrimary: Palette.white,
    secondary: Palette.secondary,
    onSecondary: Palette.white,
    tertiary: Palette.tertiary,
    onTertiary: Palette.white,
  background: Palette.black.withValues(alpha: 0.55),
    onBackground: Palette.white,
    surface: Palette.grey200,
    onSurface: Palette.white,
    error: Palette.red,
    onError: Palette.white,
    fail: Palette.red,

    textPrimary: Palette.black,
    textSecondary: Palette.grey700,
    textTertiary: Palette.grey500,

    borderColor: Palette.grey300,
    cardBackground: Palette.white,
    disabledText: Palette.grey400,
    disabledBackground: Palette.grey250,
    onDisabledBackground: Palette.white,
    divider: Palette.grey250,

    hintText: Palette.grey250,
    hintBackground: Palette.grey150,
    onHintBackground: Palette.grey500,
    success: Palette.green,
    warning: Colors.orange.shade600,
    star: Palette.star,
    blue: Palette.blue,

    // Light variant derived from primary for subtle backgrounds/selected states
    primaryLight: Palette.lighten(Palette.primary, 0.85),
    secondaryLight: Palette.lightSecondary,
    subtextLight: Palette.lightSubtext,

    // 그레이스케일 전용 색상
    accentBlack: Colors.black87,
    accentGray: Colors.grey.shade300,
    accentLightGray: Colors.grey.shade200,

    // 스켈레톤 로딩 색상 (높은 대비로 shimmer 효과 강조)
    skeletonBase: Palette.grey350, // 0xFFC8C8C8
    skeletonHighlight: Palette.grey100, // 0xFFFAFAFA
  );

  @override
  late AppTypo typo = AppTypo(typo: Pretendard(), fontColor: color.textPrimary);

  @override
  AppDeco deco = AppDeco(
    // 최소화된 그림자: 전체적으로 플랫하게 유지
    shadow: const [],
    // 카드 그림자 제거해 심플 룩
    cardShadow: const [],
    // 강조 카드도 약한 음영만 유지
    elevatedShadow: [
      BoxShadow(
        color: Palette.black.withValues(alpha: 0.06),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ],
    // 카드 데코: 경량화(그림자 제거), 라운드만 유지
    cardDecoration: BoxDecoration(
      color: Palette.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [],
    ),
    // 강조 카드 데코: 아주 미세한 그림자
    elevatedCardDecoration: BoxDecoration(
      color: Palette.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Palette.black.withValues(alpha: 0.06),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    // 아웃라인 카드 테두리도 미세한 회색으로
    outlinedCardDecoration: BoxDecoration(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Palette.grey200, width: 1),
    ),
    inputDecoration: InputDecoration(
      filled: true,
      fillColor: Palette.grey150,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Palette.grey200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Palette.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    buttonDecoration: BoxDecoration(
      color: Palette.primary,
      borderRadius: BorderRadius.circular(8),
    ),
    elevatedButtonDecoration: BoxDecoration(
      color: Palette.primary,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Palette.black.withValues(alpha: 0.1),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
  );

  @override
  AppSpacing spacing = const AppSpacing(
    extraSmall: 4,
    small: 8,
    medium: 12,
    large: 16,
    extraLarge: 24,
  );

  @override
  AppShape shape = const AppShape(
    radiusSm: 4,
    radiusMd: 8,
    radiusLg: 12,
    radiusXl: 16,
    radiusXxl: 20,
  );


  @override
  TextTheme get textTheme => TextTheme(
    displayLarge: typo.big1,
    displayMedium: typo.big2,
    displaySmall: typo.big3,
    headlineLarge: typo.headline1,
    headlineMedium: typo.headline2,
    headlineSmall: typo.headline3,
    titleLarge: typo.headline4,
    titleMedium: typo.headline5,
    titleSmall: typo.headline6,
    labelLarge: typo.button,
    bodyLarge: typo.body1,
    bodyMedium: typo.body2,
    bodySmall: typo.subtitle2,
  );
}
