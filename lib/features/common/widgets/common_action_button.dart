import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/theme_provider.dart';

enum ActionButtonStyle {
  filled, // Primary color background
  outline, // Border with transparent background
  text, // Text only, no background or border
}

class CommonActionButton extends ConsumerWidget {
  final String text;
  final VoidCallback? onTap;
  final String? url;
  final ActionButtonStyle style;
  final Color? color;
  final double height;
  final bool enabled;

  const CommonActionButton({
    required this.text,
    required this.style,
    this.onTap,
    this.url,
    this.color,
    this.height = 42,
    this.enabled = true,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final effectiveColor = color ?? theme.color.primary;
    final isDisabled =
        !enabled || (onTap == null && (url == null || url!.isEmpty));

    Future<void> handleTap() async {
      if (onTap != null) {
        onTap!();
      } else if (url != null && url!.isNotEmpty) {
        await launchUrl(Uri.parse(url!));
      }
    }

    Color backgroundColor;
    Color textColor;
    Color borderColor;

    switch (style) {
      case ActionButtonStyle.filled:
        backgroundColor = isDisabled ? theme.color.hintText : effectiveColor;
        textColor = isDisabled
            ? theme.color.textSecondary
            : theme.color.onPrimary;
        borderColor = Colors.transparent;
        break;
      case ActionButtonStyle.outline:
        backgroundColor = Colors.transparent;
        textColor = isDisabled ? theme.color.hintText : effectiveColor;
        borderColor = isDisabled ? theme.color.hintText : theme.color.hintText;
        break;
      case ActionButtonStyle.text:
        backgroundColor = Colors.transparent;
        textColor = isDisabled ? theme.color.hintText : effectiveColor;
        borderColor = Colors.transparent;
        break;
    }

    return InkWell(
      onTap: isDisabled ? null : handleTap,
      borderRadius: theme.shape.lg,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: backgroundColor,
          border: style == ActionButtonStyle.outline
              ? Border.all(color: borderColor)
              : null,
          borderRadius: theme.shape.lg,
        ),
        child: Center(
          child: Text(
            text,
            style: theme.typo.body1.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
