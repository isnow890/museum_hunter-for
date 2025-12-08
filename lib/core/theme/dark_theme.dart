import 'package:flutter/material.dart';

import 'foundation/app_spacing.dart';
import 'foundation/app_shape.dart';
import 'foundation/app_theme.dart';
import 'res/palette.dart';
import 'res/typo.dart';

class DarkTheme implements AppTheme {
  @override
  Brightness brightness = Brightness.dark;

  @override
  AppColor color = AppColor(
    primary: Palette.primary, // Deep Indigo (#3F51B5)
    onPrimary: Palette.white,
    secondary: Palette.secondary,
    onSecondary: Palette.black,
    tertiary: Palette.tertiary,
    onTertiary: Palette.black,
    background: Palette.white.withValues(alpha: 0.55),
    onBackground: Palette.black,
    surface: Palette.grey900,
    onSurface: Palette.black,
    error: Palette.red,
    onError: Palette.black,
    fail: Palette.red,

    textPrimary: Palette.white,
    textSecondary: Palette.grey300,
    textTertiary: Palette.grey500,

    borderColor: Palette.grey700,
    cardBackground: Palette.grey850,
    disabledText: Palette.grey600,
    disabledBackground: Palette.grey750,
    onDisabledBackground: Palette.black,
    divider: Palette.grey750,

    hintText: Palette.grey750,
    hintBackground: Palette.grey850,
    onHintBackground: Palette.grey500,
    success: Palette.green,
    warning: Colors.orange.shade400,
    star: Palette.star, // Removed duplicate
    blue: Palette.blue, // Removed duplicate

    primaryLight: Palette.grey700,
    secondaryLight: Palette.grey800,
    subtextLight: Palette.grey400,

    // 그레이스케일 전용 색상
    accentBlack: Colors.white70,
    accentGray: Colors.grey.shade600,
    accentLightGray: Colors.grey.shade700,

    // 스켈레톤 로딩 색상 (높은 대비로 shimmer 효과 강조)
    skeletonBase: Palette.grey850, // 0xFF1F1F1F
    skeletonHighlight: Palette.grey650, // 0xFF616161
  );

  @override
  late AppTypo typo = AppTypo(typo: Pretendard(), fontColor: color.textPrimary);

  @override
  AppDeco deco = AppDeco(
    shadow: const [],
    cardShadow: const [],
    elevatedShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.3),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ],
    cardDecoration: BoxDecoration(
      color: Palette.grey850,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [],
    ),
    elevatedCardDecoration: BoxDecoration(
      color: Palette.grey850,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    outlinedCardDecoration: BoxDecoration(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Palette.grey700, width: 1),
    ),
    inputDecoration: InputDecoration(
      filled: true,
      fillColor: Palette.grey850,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Palette.grey700),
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
          color: Colors.white.withValues(alpha: 0.1),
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
