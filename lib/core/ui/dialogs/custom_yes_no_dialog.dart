import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';
import '../buttons/common/button.dart';
import 'base_dialog.dart';

class CustomYesNoDialog extends ConsumerWidget {
  final String dialogTitle;
  final String? yesTitle;
  final String? noTitle;
  final String? content;
  final void Function()? onYes;
  final bool showNoButton;
  final Widget? contentWidget;

  const CustomYesNoDialog({
    this.noTitle = '취소',
    required this.dialogTitle,
    this.yesTitle = '확인',
    this.content,
    this.onYes,
    this.showNoButton = true,
    this.contentWidget,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return BaseDialog(
      title: dialogTitle,
      content: contentWidget ?? Text(content ?? '', style: theme.typo.body1),
      actions: [
        if (showNoButton)
          Row(
            children: [
              Expanded(
                child: Button(
                  text: noTitle,
                  type: ButtonType.flat,
                  color: theme.color.textSecondary,
                  onPressed: () =>
                      Navigator.of(context, rootNavigator: true).pop(false),
                ),
              ),
              SizedBox(width: theme.spacing.medium),
              Expanded(
                child: Button(
                  text: yesTitle,
                  type: ButtonType.flat,
                  color: theme.color.textPrimary,
                  onPressed: () {
                    onYes?.call();
                    Navigator.of(context, rootNavigator: true).pop(true);
                  },
                ),
              ),
            ],
          )
        else
          Button(
            text: yesTitle,
            type: ButtonType.flat,
            color: theme.color.textPrimary,
            onPressed: () {
              onYes?.call();
              Navigator.of(context, rootNavigator: true).pop(true);
            },
          ),
      ],
    );
  }
}

Future<bool?> showCustomYesNoDialog({
  required BuildContext context,
  required String title,
  required String content,
  String? yesTitle,
  String? noTitle,
  void Function()? onYes,
  bool showNoButton = false,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: showNoButton,
    builder: (context) => CustomYesNoDialog(
      dialogTitle: title,
      content: content,
      yesTitle: yesTitle ?? '확인',
      noTitle: noTitle ?? '취소',
      onYes: onYes,
      showNoButton: showNoButton,
    ),
  );
}
