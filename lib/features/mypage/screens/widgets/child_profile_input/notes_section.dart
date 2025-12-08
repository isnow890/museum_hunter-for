import 'package:flutter/material.dart';

import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../../../core/ui/forms/custom_text_form_field.dart';

class NotesSection extends StatelessWidget {
  const NotesSection({
    super.key,
    required this.theme,
    required this.notesController,
  });

  final AppTheme theme;
  final TextEditingController notesController;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.large),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: theme.shape.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '부가정보 (선택사항)',
                style: theme.typo.body1.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.color.textPrimary,
                ),
              ),
              SizedBox(width: theme.spacing.extraSmall),
              Icon(
                Icons.info_outline,
                size: 18,
                color: theme.color.textSecondary,
              ),
              const Spacer(),
              Text(
                'AI 심층 분석에 활용되는 정보입니다.',
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: theme.spacing.medium),
          CustomTextFormField(
            controller: notesController,
            minLines: 5,
            maxLines: 8,
            maxLength: 100,
            hintText: '아이의 성격, 특별한 관심사, 행동 특성 등을 간단히 적어주세요',
          ),
        ],
      ),
    );
  }
}
