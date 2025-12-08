import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/base/app_card.dart';
import '../../../core/ui/buttons/common/button.dart';

class BasicRequestCardWidget extends ConsumerWidget {
  final String imageAssetPath;

  final String title;
  final String subtitle;
  final String? urlToGo;
  final String? buttonText;
  final double? size;
  const BasicRequestCardWidget({
    super.key,
    required this.imageAssetPath,
    required this.title,
    required this.subtitle,
    this.urlToGo,
    this.buttonText,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: EdgeInsets.symmetric(horizontal: theme.spacing.large),
        child: AppCard(
          type: AppCardType.flat,
          padding: EdgeInsets.all(theme.spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 80,
                width: 80,
                child: Image.asset(imageAssetPath, fit: BoxFit.contain),
              ),

              SizedBox(height: theme.spacing.medium),

              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.typo.subtitle1.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.color.textPrimary,
                ),
              ),

              SizedBox(height: theme.spacing.extraSmall),

              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.typo.body1.copyWith(
                  color: theme.color.textSecondary,
                ),
              ),

              if (buttonText != null && urlToGo != null) ...[
                SizedBox(height: theme.spacing.medium),
                Button(
                  text: buttonText!,
                  size: ButtonSize.small,
                  onPressed: () async {
                    await launchUrl(Uri.parse(urlToGo!));
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
