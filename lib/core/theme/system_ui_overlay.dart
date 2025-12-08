import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 현재 앱 테마에 맞춰 상태바와 시스템 내비게이션 바의 스타일을 계산한다.
SystemUiOverlayStyle buildSystemUiOverlayStyle({
  required Brightness brightness,
  required Color systemNavigationBarColor,
}) {
  final isDarkMode = brightness == Brightness.dark;

  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness:
        isDarkMode ? Brightness.light : Brightness.dark,
    statusBarBrightness:
        isDarkMode ? Brightness.dark : Brightness.light,
    systemNavigationBarColor: systemNavigationBarColor,
    systemNavigationBarDividerColor: systemNavigationBarColor,
    systemNavigationBarIconBrightness:
        isDarkMode ? Brightness.light : Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );
}
