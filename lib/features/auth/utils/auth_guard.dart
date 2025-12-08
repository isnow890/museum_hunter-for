import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/exceptions/app_exception.dart';
import '../providers/global_notifier_provider.dart';

/// Checks if the user is authenticated and returns the UID.
///
/// Throws an [AppException] if the user is not logged in or the UID is null.
/// This is a guard function to protect provider logic that requires authentication.
///
/// - [ref]: The [Ref] to access providers.
///
/// Returns the user's UID as a [String].
String guardWithAuth(Ref ref) {
  final globalNotifier = ref.read(globalNotifierProvider.notifier);
  final global = ref.read(globalNotifierProvider);

  if (!globalNotifier.isLoggedIn || global?.uid == null) {
    throw const AppException('사용자 정보가 없습니다.');
  }
  return global!.uid;
}
