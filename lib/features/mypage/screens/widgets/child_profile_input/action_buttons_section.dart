import 'package:flutter/material.dart';

import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../../../core/ui/buttons/common/button.dart';

class ActionButtonsSection extends StatelessWidget {
  const ActionButtonsSection({
    super.key,
    required this.theme,
    required this.isEditMode,
    required this.onCancel,
    required this.onSave,
    this.isSaving = false,
  });

  final AppTheme theme;
  final bool isEditMode;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Button(
            text: '취소',
            type: ButtonType.flat,
            size: ButtonSize.medium,
            color: theme.color.textSecondary,
            onPressed: isSaving ? null : onCancel,
          ),
        ),
        SizedBox(width: theme.spacing.medium),
        Expanded(
          child: Button(
            text: isSaving ? '저장 중...' : (isEditMode ? '수정' : '저장'),
            type: ButtonType.flat,
            color: theme.color.primary,
            onPressed: isSaving ? null : onSave,
          ),
        ),
      ],
    );
  }
}
