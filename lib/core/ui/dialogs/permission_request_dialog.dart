import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/foundation/app_theme.dart';
import '../../theme/theme_provider.dart';
import '../buttons/common/button.dart';
import 'base_dialog.dart';

class PermissionItem {
  final IconData icon;
  final String title;
  final String description;

  PermissionItem({
    required this.icon,
    required this.title,
    required this.description,
  });
}

class PermissionRequestDialog extends ConsumerWidget {
  final String appName;
  final List<PermissionItem> permissions;
  final VoidCallback onConfirm;

  const PermissionRequestDialog({
    required this.appName,
    required this.permissions,
    required this.onConfirm,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return BaseDialog(
      title: '$appName은\n다음의 권한이 필요합니다.',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                ...permissions.map(
                  (permission) => _buildPermissionItem(permission, theme),
                ),
              ],
            ),
          ),
          SizedBox(height: theme.spacing.large),
          Text(
            '위 접근권한은 더 나은 서비스 제공을 위해 사용되며 다른 목적으로 활용되지 않습니다.',
            style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        Button(
          text: '확인',
          type: ButtonType.flat,
          color: theme.color.textPrimary,
          onPressed: () async {
            if (Navigator.canPop(context)) {
              Navigator.of(context).pop();
            }
            try {
              onConfirm();
            } catch (e) {
              debugPrint('onConfirm 실행 중 오류: $e');
            }
          },
        ),
      ],
    );
  }

  Widget _buildPermissionItem(PermissionItem permission, AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(permission.title, style: theme.typo.subtitle1),
                const SizedBox(height: 4),
                Text(
                  permission.description,
                  style: theme.typo.body1.copyWith(
                    color: theme.color.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showPermissionRequestDialog({
  required BuildContext context,
  required String appName,
  required List<PermissionItem> permissions,
  required VoidCallback onConfirm,
}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => PermissionRequestDialog(
      appName: appName,
      permissions: permissions,
      onConfirm: onConfirm,
    ),
  );
}
