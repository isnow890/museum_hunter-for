import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/auth_notifier_provider.dart';
import '../../features/auth/providers/global_notifier_provider.dart';
import '../../features/common/widgets/login_prompt_widget.dart';

/// Shows a standardized login prompt dialog.
void showLoginPromptDialog(
  BuildContext context, {
  LoginPromptContext promptContext = LoginPromptContext.personalFeatures,
}) {
  showDialog(
    context: context,
    builder: (context) => Dialog(
      child: SizedBox(
        width: 360,
        child: LoginPromptWidget(
          context: promptContext,
          showCancelButton: true,
        ),
      ),
    ),
  );
}

/// Executes a given [action] only if the user is authenticated.
///
/// If the user is not authenticated, it shows a login prompt dialog.
/// This function simplifies handling actions that require user authentication.
///
/// - [ref]: The [WidgetRef] to access providers.
/// - [context]: The [BuildContext] to show dialogs.
/// - [action]: The asynchronous function to execute if authenticated.
/// - [promptContext]: The context for the login prompt dialog.
Future<void> executeAuthAction({
  required WidgetRef ref,
  required BuildContext context,
  required Future<void> Function() action,
  LoginPromptContext promptContext = LoginPromptContext.personalFeatures,
}) async {
  final authState = ref.read(authNotifierProvider);
  final isAuthenticated = authState.asData?.value ?? false;
  final globalNotifier = ref.read(globalNotifierProvider.notifier);

  if (kDebugMode) {
    debugPrint('executeAuthAction 호출됨');
    debugPrint('isAuthenticated: $isAuthenticated');
    debugPrint('globalNotifier.isLoggedIn: ${globalNotifier.isLoggedIn}');
    debugPrint('promptContext: $promptContext');
  }

  if (!isAuthenticated || (isAuthenticated && !globalNotifier.isLoggedIn)) {
    if (kDebugMode) debugPrint('인증 실패 - 로그인 프롬프트 표시');
    showLoginPromptDialog(context, promptContext: promptContext);
    return;
  }

  if (kDebugMode) debugPrint('인증 성공 - 액션 실행');
  await action();
}
