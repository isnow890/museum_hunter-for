import 'package:flutter/material.dart';

/// Animation duration tokens for consistent transitions
/// 
/// Provides standardized animation durations following Material Design 3
/// guidelines for smooth and consistent user experiences.
class AppAnimation {
  const AppAnimation._();

  /// Ultra-fast animations (100ms)
  /// Used for: Button press feedback, switch toggles
  static const Duration ultraFast = Duration(milliseconds: 100);

  /// Fast animations (150ms) 
  /// Used for: Small component transitions, hover effects
  static const Duration fast = Duration(milliseconds: 150);

  /// Standard animations (200ms)
  /// Used for: Most UI transitions, dialog animations
  static const Duration standard = Duration(milliseconds: 200);

  /// Slow animations (300ms)
  /// Used for: Page transitions, complex animations
  static const Duration slow = Duration(milliseconds: 300);

  /// Extra slow animations (500ms)
  /// Used for: Loading states, major layout changes
  static const Duration extraSlow = Duration(milliseconds: 500);

  /// Custom curve for smooth material-like animations
  static const Curve defaultCurve = Curves.easeInOut;
  
  /// Fast curve for button interactions
  static const Curve fastCurve = Curves.easeOut;
  
  /// Smooth curve for layout transitions
  static const Curve smoothCurve = Curves.easeInOutCubic;
}