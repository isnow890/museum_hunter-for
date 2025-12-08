import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import '../exceptions/app_exception.dart';
import '../ui/feedback/feedback_widgets.dart';

/// Global Riverpod observer for unified error handling/logging.
///
/// - Detects AsyncValue errors from any provider and logs them.
/// - Sends non-AppException errors to Crashlytics.
/// - Shows user-facing toast for AppException (throttled to avoid spam).
class AppProviderObserver extends ProviderObserver {
  DateTime? _lastToastAt;
  String? _lastToastMessage;
  static const Duration _toastThrottle = Duration(seconds: 2);

  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    // Only react to AsyncValue providers
    if (newValue is AsyncValue) {
      if (newValue.hasError) {
        final err = newValue.asError?.error;
        final st = newValue.asError?.stackTrace;
        _handleError(provider, err, st);
      }
    }
  }

  void _handleError(
    ProviderBase<Object?> provider,
    Object? error,
    StackTrace? stackTrace,
  ) {
    if (error == null) return;

    // Development logs
    debugPrint('[Riverpod][${provider.name ?? provider.runtimeType}] Error: $error');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }

    // Crashlytics: record all errors (non-fatal)
    try {
      // AppException인 경우 추가 정보 포함하여 기록
      if (error is AppException) {
        FirebaseCrashlytics.instance.recordError(
          error,
          stackTrace ?? error.stackTrace,
          fatal: false,
          information: [
            DiagnosticsProperty('type', error.runtimeType),
            DiagnosticsProperty('message', error.message),
            if (error.error != null)
              DiagnosticsProperty('originalError', error.error),
            DiagnosticsProperty('provider', provider.name ?? provider.runtimeType),
          ],
        );
      } else {
        FirebaseCrashlytics.instance.recordError(error, stackTrace);
      }
    } catch (_) {
      // ignore crashlytics failures
    }

    // User-facing toast for AppException only (throttled)
    if (error is AppException) {
      final now = DateTime.now();
      final message = error.message;
      final shouldToast = _lastToastAt == null ||
          now.difference(_lastToastAt!) > _toastThrottle ||
          _lastToastMessage != message;

      if (shouldToast) {
        _lastToastAt = now;
        _lastToastMessage = message;
        // Contextless toast to avoid needing BuildContext here
        showToast(message);
      }
    }
  }
}

