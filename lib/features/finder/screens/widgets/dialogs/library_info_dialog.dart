import '../../../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/storage/local_storage_provider.dart';
import '../../../../../core/storage/storage_keys.dart';
import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/ui/buttons/common/button.dart';
import '../../../../../core/ui/dialogs/base_dialog.dart';
import '../../../../../gen/assets.gen.dart';

/// 도서관 안내 다이얼로그
class LibraryInfoDialog extends ConsumerStatefulWidget {
  const LibraryInfoDialog({super.key});

  @override
  ConsumerState<LibraryInfoDialog> createState() => _LibraryInfoDialogState();
}

class _LibraryInfoDialogState extends ConsumerState<LibraryInfoDialog> {
  bool _dontShowAgain = false;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return BaseDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: theme.spacing.large),
          _buildIcon(),
          SizedBox(height: theme.spacing.large),
          _buildTitle(theme),
          SizedBox(height: theme.spacing.medium),
          _buildDescription(theme),
          SizedBox(height: theme.spacing.large),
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

  Widget _buildIcon() {
    return Center(
      child: Image.asset(
        Assets.images.states.cobook.path,
        width: 140,
        height: 100,
      ),
    );
  }

  Widget _buildTitle(AppTheme theme) {
    return Text(
      '도서관이 표시됩니다',
      style: theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDescription(AppTheme theme) {
    return Text(
      '국공립에서 운영하는 도서관이\n지도에 함께 표시됩니다.📚',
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
      final prefs = await ref.read(sharedPreferencesProvider.future);
      await prefs.setBool(StorageKeys.showLibraryInfoDialog, false);
    }
    Navigator.of(context).pop();
  }
}

/// 도서관 안내 다이얼로그를 표시하는 헬퍼 함수
Future<void> showLibraryInfoDialogIfNeeded(
  BuildContext context,
  WidgetRef ref,
) async {
  final prefs = await ref.read(sharedPreferencesProvider.future);
  final shouldShow = prefs.getBool(StorageKeys.showLibraryInfoDialog) ?? true;

  if (shouldShow) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LibraryInfoDialog(),
    );
  }
}
