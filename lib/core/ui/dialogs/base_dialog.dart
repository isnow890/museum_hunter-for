import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';

class BaseDialog extends ConsumerWidget {
  const BaseDialog({super.key, this.title, this.content, this.actions});

  final String? title;
  final Widget? content;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Dialog(
      backgroundColor: theme.color.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: theme.shape.xl),
      insetPadding: EdgeInsets.symmetric(
        horizontal: theme.spacing.extraLarge + theme.spacing.large,
        vertical: theme.spacing.extraLarge,
      ),
      child: Container(
        constraints: const BoxConstraints(minWidth: 280.0, maxWidth: 400.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Container(
                decoration: BoxDecoration(
                  color: theme.color.hintBackground.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(theme.shape.radiusXl),
                    topRight: Radius.circular(theme.shape.radiusXl),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(
                  theme.spacing.large,
                  theme.spacing.extraLarge,
                  theme.spacing.large,
                  theme.spacing.large,
                ),
                child: Text(
                  title!,
                  style: theme.typo.headline6.copyWith(
                    fontWeight: theme.typo.semiBold,
                    color: theme.color.textPrimary,
                  ),
                ),
              ),
            if (content != null)
              Padding(
                padding: EdgeInsets.all(theme.spacing.large),
                child: content!,
              ),
            if (actions != null && actions!.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  theme.spacing.large,
                  0,
                  theme.spacing.large,
                  theme.spacing.large,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: actions!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 편리한 사용을 위한 함수형 래퍼
Future<T?> showBaseDialog<T>({
  required BuildContext context,
  String? title,
  Widget? content,
  List<Widget>? actions,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) =>
        BaseDialog(title: title, content: content, actions: actions),
  );
}
