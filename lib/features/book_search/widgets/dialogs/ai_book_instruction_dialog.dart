import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/dialogs/base_dialog.dart';
import '../../../../core/ui/buttons/common/button.dart';
import '../../providers/ai_book_instruction_provider.dart';

/// AI 책 분석 안내 다이얼로그
class AiBookInstructionDialog extends ConsumerStatefulWidget {
  const AiBookInstructionDialog({super.key});

  @override
  ConsumerState<AiBookInstructionDialog> createState() =>
      _AiBookInstructionDialogState();
}

class _AiBookInstructionDialogState
    extends ConsumerState<AiBookInstructionDialog> {
  bool _dontShowAgain = false;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return BaseDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: theme.spacing.medium),

          // 안내 이미지
          ClipRRect(
            borderRadius: BorderRadius.circular(theme.shape.radiusMd),
            child: Image.asset(
              'assets/images/pics/ai_book_instruction.png',
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),

          SizedBox(height: theme.spacing.medium),

          // 제목
          Text(
            'AI가 책 내용을 분석합니다',
            style: theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: theme.spacing.small),

          // 설명
          Text(
            '카메라로 책의 표지를 촬영하면\nAI가 분석하여 책 제목을 입력해드려요 📚',
            style: theme.typo.body1.copyWith(
              color: theme.color.textSecondary,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: theme.spacing.medium),

          // "다시 표시 안함" 체크박스
          InkWell(
            onTap: () {
              setState(() {
                _dontShowAgain = !_dontShowAgain;
              });
            },
            borderRadius: theme.shape.md,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: theme.spacing.small),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _dontShowAgain
                            ? theme.color.primary
                            : theme.color.textSecondary.withValues(alpha: 0.3),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(4),
                      color: _dontShowAgain
                          ? theme.color.primary
                          : Colors.transparent,
                    ),
                    child: _dontShowAgain
                        ? Icon(
                            Icons.check,
                            size: 14,
                            color: theme.color.onPrimary,
                          )
                        : null,
                  ),
                  SizedBox(width: theme.spacing.small),
                  Expanded(
                    child: Text(
                      '다시 표시 안함',
                      style: theme.typo.body2.copyWith(
                        color: theme.color.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        Button(
          text: '확인',
          width: double.infinity,
          type: ButtonType.flat,
          onPressed: () async {
            if (_dontShowAgain) {
              final service = ref.read(aiBookInstructionServiceProvider);
              await service.setDontShowAgain(true);
            }
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

/// AI 책 분석 안내 다이얼로그를 표시합니다
Future<void> showAiBookInstructionDialog(BuildContext context, WidgetRef ref) async {
  final service = ref.read(aiBookInstructionServiceProvider);
  final shouldShow = await service.shouldShowInstruction();
  if (!shouldShow) return;

  if (context.mounted) {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AiBookInstructionDialog(),
    );
  }
}
