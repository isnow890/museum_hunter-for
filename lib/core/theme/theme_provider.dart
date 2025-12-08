import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'foundation/app_theme.dart';
import 'light_theme.dart';
import 'dark_theme.dart';
import '../storage/local_storage_provider.dart';
import '../storage/storage_keys.dart';
import '../services/analytics/analytics_provider.dart';
import '../services/analytics/analytics_events.dart';

part 'theme_provider.g.dart';

/// 앱 테마 모드 열거형
enum AppThemeMode { light, dark, system }

/// 앱의 테마를 관리하는 `ThemeService`의 인스턴스를 제공하는 `NotifierProvider`입니다.
///
/// 이 프로바이더를 통해 앱의 현재 테마(`AppTheme`)에 접근하고, 테마 관련 설정을 변경할 수 있습니다.
@riverpod
class ThemeService extends _$ThemeService {
  AppThemeMode _themeMode = AppThemeMode.system;

  /// `ThemeService`가 처음 생성될 때 호출되며, 초기 테마를 설정합니다.
  ///
  /// 현재는 항상 `LightTheme`을 반환하여 라이트 모드만 지원합니다.
  @override
  AppTheme build() {
    // 기본값은 라이트 테마. 실제 값은 loadFromPrefs에서 복원
    return LightTheme();
  }

  /// 현재 테마를 토글합니다.
  ///
  /// 현재는 다크 모드를 지원하지 않으므로, 이 메서드를 호출해도 아무 동작도 하지 않습니다.
  Future<void> toggleTheme() async {
    final isDark = state.brightness == Brightness.dark;
    await setDarkMode(!isDark);
  }

  Future<void> setDarkMode(bool enable) async {
    _themeMode = enable ? AppThemeMode.dark : AppThemeMode.light;
    state = enable ? DarkTheme() : LightTheme();
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      await prefs.setString(StorageKeys.themeMode, _themeMode.name);
      debugPrint('✅ 테마 모드 설정 저장됨: ${_themeMode.name}');
      // Analytics: theme change event + user property
      final themeValue = enable ? 'dark' : 'light';
      // ignore: unawaited_futures
      ref
          .read(analyticsServiceProvider)
          .logEvent(
            AnalyticsEvents.themeChanged,
            params: {AnalyticsParams.theme: themeValue},
          );
      // ignore: unawaited_futures
      ref
          .read(analyticsServiceProvider)
          .setUserProperty(
            name: AnalyticsUserProperties.themePreference,
            value: themeValue,
          );
    } catch (e) {
      debugPrint('❌ 테마 모드 설정 저장 실패: $e');
    }
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    _themeMode = mode;

    bool isDark;
    switch (mode) {
      case AppThemeMode.light:
        isDark = false;
        break;
      case AppThemeMode.dark:
        isDark = true;
        break;
      case AppThemeMode.system:
        final window = WidgetsBinding.instance.platformDispatcher;
        isDark = window.platformBrightness == Brightness.dark;
        break;
    }

    state = isDark ? DarkTheme() : LightTheme();

    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      await prefs.setString(StorageKeys.themeMode, mode.name);
      debugPrint('✅ 테마 모드 설정 저장됨: ${mode.name}, 다크모드: $isDark');

      // Analytics: theme change event + user property
      final themeValue = mode == AppThemeMode.system
          ? 'system'
          : (isDark ? 'dark' : 'light');
      // ignore: unawaited_futures
      ref
          .read(analyticsServiceProvider)
          .logEvent(
            AnalyticsEvents.themeChanged,
            params: {AnalyticsParams.theme: themeValue},
          );
      // ignore: unawaited_futures
      ref
          .read(analyticsServiceProvider)
          .setUserProperty(
            name: AnalyticsUserProperties.themePreference,
            value: themeValue,
          );
    } catch (e) {
      debugPrint('❌ 테마 모드 설정 저장 실패: $e');
    }
  }

  AppThemeMode get themeMode => _themeMode;

  /// 시스템 테마 변경 시 즉시 반영하기 위한 메서드
  void updateSystemTheme() {
    if (_themeMode == AppThemeMode.system) {
      final window = WidgetsBinding.instance.platformDispatcher;
      final isDark = window.platformBrightness == Brightness.dark;
      state = isDark ? DarkTheme() : LightTheme();
      debugPrint('✅ 시스템 테마 변경 즉시 적용: ${isDark ? "다크" : "라이트"}');
    }
  }

  Future<void> loadFromPrefs() async {
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      final themeModeString = prefs.getString(StorageKeys.themeMode);
      final isDarkSaved = prefs.getBool(
        StorageKeys.themeModeDeprecated,
      ); // 기존 설정 호환성을 위해 유지

      debugPrint('🔍 테마 설정 로딩 중: $themeModeString, 기존 설정: $isDarkSaved');

      // 새로운 테마 모드 시스템 우선 확인
      if (themeModeString != null) {
        try {
          _themeMode = AppThemeMode.values.firstWhere(
            (mode) => mode.name == themeModeString,
          );
        } catch (e) {
          _themeMode = AppThemeMode.system; // 잘못된 값이면 시스템 기본값
        }
      } else if (isDarkSaved != null) {
        // 기존 설정이 있으면 마이그레이션
        _themeMode = isDarkSaved ? AppThemeMode.dark : AppThemeMode.light;
        await prefs.setString(StorageKeys.themeMode, _themeMode.name);
        await prefs.remove(StorageKeys.themeModeDeprecated); // 기존 설정 제거
      } else {
        // 첫 실행이면 시스템 설정을 기본값으로
        _themeMode = AppThemeMode.system;
        await prefs.setString(StorageKeys.themeMode, _themeMode.name);
      }

      // 선택된 테마 모드에 따라 실제 테마 적용
      bool isDark;
      switch (_themeMode) {
        case AppThemeMode.light:
          isDark = false;
          break;
        case AppThemeMode.dark:
          isDark = true;
          break;
        case AppThemeMode.system:
          final window = WidgetsBinding.instance.platformDispatcher;
          isDark = window.platformBrightness == Brightness.dark;
          break;
      }

      state = isDark ? DarkTheme() : LightTheme();
      debugPrint('✅ 테마 모드 적용됨: ${_themeMode.name}, 다크모드: $isDark');
    } catch (e) {
      // 오류 발생 시 시스템 테마로 설정
      debugPrint('❌ 테마 설정 로딩 실패: $e');
      _themeMode = AppThemeMode.system;
      final window = WidgetsBinding.instance.platformDispatcher;
      final systemIsDark = window.platformBrightness == Brightness.dark;
      state = systemIsDark ? DarkTheme() : LightTheme();
    }
  }

  /// 현재 적용된 테마의 밝기(`Brightness`)를 반환합니다.
  ///
  /// `Brightness.light` 또는 `Brightness.dark` 값을 가집니다.
  Brightness getCurrentTheme() {
    return state.brightness;
  }

  /// 현재 `AppTheme`에 기반한 `Material` 디자인의 `ThemeData` 객체를 반환합니다.
  ///
  /// 이 `ThemeData` 객체는 `MaterialApp`의 `theme` 속성에 직접 할당되어
  /// 앱 전체의 위젯에 테마를 적용합니다.
  ThemeData get themeData {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: state.color.primary,
          brightness: state.brightness,
        ).copyWith(
          primary: state.color.primary,
          onPrimary: state.color.onPrimary,
          secondary: state.color.secondary,
          onSecondary: state.color.onSecondary,
          tertiary: state.color.tertiary,
          onTertiary: state.color.onTertiary,
          surface: state.color.surface,
          onSurface: state.color.onSurface,
          error: state.color.error,
          onError: state.color.onError,
        );

    return ThemeData(
      colorScheme: scheme,
      primaryColor: state.color.primary,
      useMaterial3: true,

      /// 스캐폴드(Scaffold)의 배경색을 현재 테마의 표면 색상으로 설정합니다.
      scaffoldBackgroundColor: state.color.surface,

      /// 앱의 기본 텍스트 테마를 설정합니다.
      /// Pretendard 폰트와 현재 테마의 밝기를 사용합니다.
      textTheme: ThemeData(
        brightness: state.brightness,
        fontFamily: 'Pretendard',
      ).textTheme,

      /// 앱 바(AppBar)의 테마를 설정합니다.
      appBarTheme: _buildAppBarTheme(),

      /// 바텀 시트(BottomSheet)의 테마를 설정합니다.
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent, // 투명한 배경색
      ),

      // Common controls adopt primary color
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: state.color.primary,
          foregroundColor: state.color.onPrimary,
          textStyle: state.textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: state.color.primary,
          side: BorderSide(color: state.color.primary),
          textStyle: state.textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: state.color.primary,
          textStyle: state.textTheme.labelLarge,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return state.color.disabledBackground;
          }
          return state.color.accentBlack; // 더 진한 썸(항상 검은계열)
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          final base = state.color.accentBlack;
          if (states.contains(WidgetState.disabled)) {
            return base.withValues(alpha: 0.2);
          }
          // 선택 시 더 진한 트랙, 비선택 시도 기존보다 진하게
          final alpha = states.contains(WidgetState.selected) ? 0.6 : 0.4;
          return base.withValues(alpha: alpha);
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((_) => state.color.primary),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((_) => state.color.primary),
      ),
    );
  }

  /// 앱 바(AppBar)의 테마를 빌드하는 private 헬퍼 메서드입니다.
  ///
  /// 앱 바의 배경색, 그림자, 아이콘 색상, 타이틀 텍스트 스타일 등을 현재 테마에 맞게 설정합니다.
  AppBarTheme _buildAppBarTheme() {
    return AppBarTheme(
      backgroundColor: state.color.surface, // 앱 바 배경색
      elevation: 0, // 앱 바 그림자 제거
      centerTitle: false, // 타이틀을 중앙에 배치하지 않음
      iconTheme: IconThemeData(color: state.color.textPrimary), // 아이콘 색상
      titleTextStyle: const TextStyle(
        fontFamily: 'Pretendard',
        fontWeight: FontWeight.w600, // 타이틀 텍스트 굵기
      ).copyWith(color: state.color.textPrimary), // 타이틀 텍스트 색상
    );
  }
}
