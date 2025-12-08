import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';
import '../buttons/common/button.dart';

/// 권한 안내 컨테이너 위젯
/// 
/// app_dialogs.dart에서 반복적으로 사용되는 권한 안내 Container decoration을
/// 공통화한 위젯입니다.
class PermissionInfoContainer extends ConsumerWidget {
  final String title;
  final String description;
  final EdgeInsetsGeometry? padding;

  const PermissionInfoContainer({
    super.key,
    required this.title,
    required this.description,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    
    return Container(
      decoration: BoxDecoration(
        color: theme.color.hintBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.typo.subtitle1.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: theme.typo.body1.copyWith(
              color: theme.color.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 권한 다이얼로그용 두 버튼 액션 위젯
/// 
/// app_dialogs.dart에서 반복적으로 사용되는 Row with two Expanded Buttons 패턴을
/// 공통화한 위젯입니다.
class DialogTwoButtonActions extends ConsumerWidget {
  final String cancelText;
  final String confirmText;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final Color? cancelColor;
  final Color? confirmColor;

  const DialogTwoButtonActions({
    super.key,
    this.cancelText = '취소',
    this.confirmText = '확인',
    this.onCancel,
    this.onConfirm,
    this.cancelColor,
    this.confirmColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    
    return Row(
      children: [
        Expanded(
          child: Button(
            type: ButtonType.flat,
            text: cancelText,
            color: cancelColor ?? theme.color.textSecondary,
            onPressed: onCancel ?? () => Navigator.of(context, rootNavigator: true).pop(false),
          ),
        ),
        SizedBox(width: theme.spacing.medium),
        Expanded(
          child: Button(
            type: ButtonType.flat,
            text: confirmText,
            color: confirmColor ?? theme.color.textPrimary,
            onPressed: onConfirm ?? () => Navigator.of(context, rootNavigator: true).pop(true),
          ),
        ),
      ],
    );
  }
}
