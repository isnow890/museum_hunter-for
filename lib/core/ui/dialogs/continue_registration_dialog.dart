import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';
import '../buttons/common/button.dart';
import 'base_dialog.dart';

class ContinueRegistrationDialog extends ConsumerWidget {
  const ContinueRegistrationDialog({super.key, required this.registeredCount});

  final int registeredCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return BaseDialog(
      title: '자녀 정보 등록 완료',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$registeredCount명의 자녀 정보가 등록되었습니다.',
            style: theme.typo.body1.copyWith(color: theme.color.textPrimary),
          ),
          SizedBox(height: theme.spacing.medium),
          Text(
            '추가로 등록할 자녀가 더 있나요?',
            style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
          ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: Button(
                text: '완료',
                type: ButtonType.flat,
                color: theme.color.textSecondary,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            SizedBox(width: theme.spacing.small),
            Expanded(
              child: Button(
                text: '추가 등록',
                type: ButtonType.flat,
                color: theme.color.primary,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 다이얼로그를 표시하는 헬퍼 함수
  static Future<bool?> show(BuildContext context, int registeredCount) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ContinueRegistrationDialog(
        registeredCount: registeredCount,
      ),
    );
  }
}
