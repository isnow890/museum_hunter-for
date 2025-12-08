import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/base/app_card.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../models/ai_analysis.dart';

class TotalScoreSummary extends ConsumerWidget {
  final PlaceAiAnalysis analysis;
  const TotalScoreSummary({super.key, required this.analysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return AppCard(
      type: AppCardType.primary,
      padding: EdgeInsets.all(theme.spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '종합 평가',
            style: theme.typo.headline6.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
          SizedBox(height: theme.spacing.large),
          Center(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      analysis.totalScore.toStringAsFixed(1),
                      style: theme.typo.headline1.copyWith(
                        color: theme.color.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 48.0,
                      ),
                    ),
                    SizedBox(width: theme.spacing.xSmall),
                    Text(
                      '/ 5.0',
                      style: theme.typo.body1.copyWith(
                        color: theme.color.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: theme.spacing.medium),
                SizedBox(
                  width: 120,
                  child: AppSkeletonizer(
                    enabled: true,
                    child: LinearProgressIndicator(
                      value: analysis.totalScore / 5.0,
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.color.primary,
                      ),
                      minHeight: 3,
                    ),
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

class ReliabilityIndicator extends ConsumerWidget {
  final double score;
  const ReliabilityIndicator({super.key, required this.score});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    Color indicatorColor;
    String label;
    IconData icon;

    if (score >= 0.8) {
      indicatorColor = theme.color.success;
      label = '높은 신뢰도';
      icon = Icons.verified;
    } else if (score >= 0.6) {
      indicatorColor = theme.color.warning;
      label = '보통 신뢰도';
      icon = Icons.info;
    } else {
      indicatorColor = theme.color.error;
      label = '낮은 신뢰도';
      icon = Icons.warning;
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Container(
        padding: EdgeInsets.all(theme.spacing.medium),
        decoration: BoxDecoration(
          color: theme.color.cardBackground,
          borderRadius: theme.shape.md,
          border: Border.all(
            color: theme.color.borderColor.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: indicatorColor, size: 20),
            SizedBox(width: theme.spacing.small),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI 신뢰도',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.textSecondary,
                    ),
                  ),
                  Text(
                    label,
                    style: theme.typo.body1.copyWith(
                      color: theme.color.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${(score).toInt()}%',
              style: theme.typo.body1.copyWith(
                color: indicatorColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
