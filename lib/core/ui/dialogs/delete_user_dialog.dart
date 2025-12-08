import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';
import 'custom_yes_no_dialog.dart';

class DeleteUserDialog extends ConsumerWidget {
  const DeleteUserDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomYesNoDialog(
      dialogTitle: '회원 탈퇴',
      contentWidget: _buildDeleteUserContent(ref),
      yesTitle: '탈퇴하기',
    );
  }

  Widget _buildDeleteUserContent(WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('정말로 탈퇴하시겠습니까?', style: theme.typo.subtitle1),
        SizedBox(height: theme.spacing.small),
        Text(
          '탈퇴 시 아래 내용을 확인해주세요:',
          style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
        ),
        SizedBox(height: theme.spacing.small),
        Text(
          '• 모든 개인 정보는 즉시 삭제됩니다',
          style: theme.typo.body2.copyWith(
            color: theme.color.textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: theme.spacing.small),
        Text(
          '• 작성한 게시글 및 댓글은 삭제되지 않습니다',
          style: theme.typo.body2.copyWith(
            color: theme.color.textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

Future<bool?> showDeleteUserDialog({required BuildContext context}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (context) => const DeleteUserDialog(),
  );
}

