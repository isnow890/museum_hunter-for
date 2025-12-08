import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/ui/buttons/common/button.dart';
import '../../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../../places/models/places.dart';

class BottomButtonsSection extends ConsumerWidget {
  final FetchPlacesResponse model;
  const BottomButtonsSection({super.key, required this.model});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.large,
          vertical: theme.spacing.small,
        ),
        decoration: BoxDecoration(color: theme.color.onSurface),
        child: Row(
          children: [
            Expanded(
              child: Button(
                onPressed: () async {
                  if (model.siteUrl == null || model.siteUrl!.isEmpty) {
                    showToastMessage(context, '해당 정보를 제공할 수 없습니다.');
                    return;
                  }
                  final uri = Uri.parse(model.siteUrl!);
                  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
                  if (!ok && context.mounted) {
                    showToastMessage(context, '앱을 열 수 없습니다.');
                  }
                },
                text: '웹사이트',
                type: ButtonType.flat,
                color: theme.color.textPrimary,
              ),
            ),
            SizedBox(width: theme.spacing.small),
            Expanded(
              child: Button(
                onPressed: () async {
                  if (model.viewingGuideUrl == null || model.viewingGuideUrl!.isEmpty) {
                    showToastMessage(context, '해당 정보를 제공할 수 없습니다.');
                    return;
                  }
                  final uri = Uri.parse(model.viewingGuideUrl!);
                  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
                  if (!ok && context.mounted) {
                    showToastMessage(context, '앱을 열 수 없습니다.');
                  }
                },
                text: '관람정보',
                width: double.infinity,
                type: ButtonType.flat,
                color: theme.color.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
