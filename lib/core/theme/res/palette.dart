import 'package:flutter/material.dart';

abstract class Palette {
  /// Chromatic color (유채색)
  static Color green = const Color(0xFF5AC463);
  static Color red = const Color(0xFFFB432F);
  static Color yellow = const Color(0xFFFEC85B);
  static Color star = const Color(0xFFFFD700);
  static Color blue = Colors.blue;

  // static Color primary = const Color(0xff0a6262);
  // static Color lightTeal = const Color(0xff98C4C4);
  // static Color darkSlateGray = const Color(0xff669999);

  // static Color primary = const Color(0xFF1B3D6A);

  static Color primary = const Color(0xFF3F51B5);

  static Color secondary = const Color(0xFFFB432F);
  static Color tertiary = const Color(0xFFFEC85B);

  // 100명 이상 1,000명 미만
  static const Color level1 = Color(0xFF7B9CD3); // 중간 하늘색

  // 1,000명 이상 10,000명 미만
  static const Color level2 = Color(0xFFF4B942); // 진한 청색

  // 10,000명 이상
  static const Color level3 = Color(0xFFE15554); // 깊은 남색

  /// Achromatic color (무채색)
  static Color white = const Color(0xFFFFFFFF);
  static Color grey100 = const Color(0xFFFAFAFA);
  static Color grey150 = const Color(0xFFF5F5F5);
  static Color grey200 = const Color(0xFFEFEFEF);
  static Color grey250 = const Color(0xFFE8E8E8);

  static Color grey300 = const Color(0xFFDFDFDF);
  static Color grey350 = const Color(0xFFC8C8C8);
  static Color grey400 = const Color(0xFFB7B7B7);
  static Color grey500 = const Color(0xFF949494);
  static Color grey600 = const Color(0xFF777777);
  static Color grey650 = const Color(0xFF616161);
  static Color grey700 = const Color(0xFF555555);
  static Color grey750 = const Color(0xFF3E3E3E);
  static Color grey770 = const Color(0xFF383838);
  static Color grey800 = const Color(0xFF2A2A2A);
  static Color grey850 = const Color(0xFF1F1F1F);
  static Color grey870 = const Color(0xFF1A1A1A);
  static Color grey900 = const Color(0xFF111111);
  static Color black = const Color(0xFF000000);

  static Color kakao = const Color(0xFFFEE500);
  static Color naver = const Color(0xFF03C75A);

  static Color apple = const Color(0xFF000000);

  static Color lightIndigo = const Color(0xFFE8EAF6);

  static Color lightSubtext = const Color(0xFF757575);

  static Color lightSecondary = const Color(0xFFFFEBEE);

  /// Utilities
  /// Lighten a color by blending its HSL lightness toward white.
  /// amount: 0.0 (no change) .. 1.0 (white)
  static Color lighten(Color color, [double amount = 0.7]) {
    amount = amount.clamp(0.0, 1.0);
    final hsl = HSLColor.fromColor(color);
    final l = hsl.lightness;
    final newL = (l + (1 - l) * amount).clamp(0.0, 1.0);
    return hsl.withLightness(newL).toColor();
  }
}
