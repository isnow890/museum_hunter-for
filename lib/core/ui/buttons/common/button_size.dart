part of 'button.dart';

/// 버튼 크기
enum ButtonSize {
  small,
  medium,
  large;

  double get padding {
    switch (this) {
      case ButtonSize.small:
        return 10;
      case ButtonSize.medium:
        return 14;
      case ButtonSize.large:
        return 18;
    }
  }

  double get minHeight {
    switch (this) {
      case ButtonSize.small:
        return 36; // iOS tap target 권장 최소치 근접
      case ButtonSize.medium:
        return 44; // 기본 버튼 높이
      case ButtonSize.large:
        return 52; // 강조 CTA용
    }
  }

  TextStyle getTextStyle(AppTheme theme) {
    switch (this) {
      case ButtonSize.small:
        return theme.typo.body2.copyWith(fontWeight: theme.typo.semiBold);
      case ButtonSize.medium:
        return theme.typo.button;
      case ButtonSize.large:
        return theme.typo.headline3;
    }
  }
}
