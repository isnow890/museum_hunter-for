import '../../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/dialogs/base_dialog.dart';
import '../../../../core/ui/buttons/common/button.dart';
import '../../providers/barcode_instruction_provider.dart';

/// 바코드 스캔 안내 다이얼로그
class BarcodeInstructionDialog extends ConsumerStatefulWidget {
  const BarcodeInstructionDialog({super.key});

  @override
  ConsumerState<BarcodeInstructionDialog> createState() =>
      _BarcodeInstructionDialogState();
}

class _BarcodeInstructionDialogState
    extends ConsumerState<BarcodeInstructionDialog> {
  bool _dontShowAgain = false;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return BaseDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: theme.spacing.medium),
          _buildInstructionImage(theme),
          SizedBox(height: theme.spacing.medium),
          _buildTitle(theme),
          SizedBox(height: theme.spacing.small),
          _buildDescription(theme),
          SizedBox(height: theme.spacing.medium),
          _buildDontShowAgainCheckbox(theme),
        ],
      ),
      actions: [
        Button(
          text: '확인',
          width: double.infinity,
          type: ButtonType.flat,
          onPressed: () => _handleConfirm(context),
        ),
      ],
    );
  }

  Widget _buildInstructionImage(AppTheme theme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(theme.shape.radiusMd),
      child: Image.asset(
        'assets/images/pics/barcode_instruction1.png',
        width: double.infinity,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildTitle(AppTheme theme) {
    return Text(
      '책 뒷표지의 ISBN-13 바코드를\n스캔해주세요',
      style: theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDescription(AppTheme theme) {
    return Text(
      '빨간 박스로 표시된 바코드 부분에\n카메라를 맞춰주세요 📖',
      style: theme.typo.body1.copyWith(
        color: theme.color.textSecondary,
        height: 1.4,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDontShowAgainCheckbox(AppTheme theme) {
    return InkWell(
      onTap: () => setState(() => _dontShowAgain = !_dontShowAgain),
      borderRadius: theme.shape.md,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: theme.spacing.small),
        child: Row(
          children: [
            _buildCheckbox(theme),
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
    );
  }

  Widget _buildCheckbox(AppTheme theme) {
    return Container(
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
        color: _dontShowAgain ? theme.color.primary : Colors.transparent,
      ),
      child: _dontShowAgain
          ? Icon(Icons.check, size: 14, color: theme.color.onPrimary)
          : null,
    );
  }

  Future<void> _handleConfirm(BuildContext context) async {
    if (_dontShowAgain) {
      final service = ref.read(barcodeInstructionServiceProvider);
      await service.setDontShowAgain(true);
    }
    Navigator.of(context).pop();
  }
}

/// 바코드 스캔 안내 다이얼로그를 표시합니다
Future<void> showBarcodeInstructionDialog(BuildContext context, WidgetRef ref) async {
  final service = ref.read(barcodeInstructionServiceProvider);
  final shouldShow = await service.shouldShowInstruction();
  if (!shouldShow) return;

  if (context.mounted) {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const BarcodeInstructionDialog(),
    );
  }
}
