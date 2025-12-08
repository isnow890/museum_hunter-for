import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'splash_provider.g.dart';

@Riverpod(keepAlive: true)
class SplashCompleted extends _$SplashCompleted {
  @override
  bool build() => false;

  void complete() {
    state = true;
  }

  void reset() {
    debugPrint('🔄 [SPLASH] SplashProvider.reset() called!');
    debugPrint('📍 [SPLASH] Stack trace: ${StackTrace.current}');
    state = false;
  }
}