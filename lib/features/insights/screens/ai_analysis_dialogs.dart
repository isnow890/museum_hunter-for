import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/base_bottom_sheet.dart';
import '../../../../core/ui/buttons/common/button.dart';
import '../models/ai_analysis.dart';

class ScoreReasonDialog extends ConsumerWidget {
  final String title;
  final double score;
  final List<String> reason;
  const ScoreReasonDialog({
    super.key,
    required this.title,
    required this.score,
    required this.reason,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return BaseBottomSheet(
      title: title,
      showCloseButton: true,
      isDraggable: true,
      initialChildSize: 0.66, // Approximately 2/3 of the screen height
      minChildSize: 0.3,
      maxChildSize: 0.9,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.small,
              vertical: theme.spacing.xSmall,
            ),
            decoration: BoxDecoration(
              color: theme.color.primary.withValues(alpha: 0.1),
              borderRadius: theme.shape.sm,
            ),
            child: Text(
              '점수: ${score.toStringAsFixed(1)}',
              style: theme.typo.body2.copyWith(
                color: theme.color.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: theme.spacing.medium),
          ...reason.map(
            (text) => Padding(
              padding: EdgeInsets.only(bottom: theme.spacing.small),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    margin: EdgeInsets.only(top: 8, right: theme.spacing.small),
                    decoration: BoxDecoration(
                      color: theme.color.textSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      text,
                      style: theme.typo.body2.copyWith(
                        color: theme.color.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: theme.spacing.large),
          SizedBox(
            width: double.infinity,
            child: Button(
              text: '확인',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

class AllReasonsDialog extends ConsumerWidget {
  final PlaceAiAnalysis analysis;
  const AllReasonsDialog({super.key, required this.analysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    final categories = [
      {
        'title': '접근성',
        'score': analysis.accessibilityScore,
        'reasons': analysis.accessibilityReason,
        'reliability': analysis.accessibilityReliabilityScore,
      },
      {
        'title': '교육 다양성',
        'score': analysis.educationalScore,
        'reasons': analysis.educationalReason,
        'reliability': analysis.educationalReliabilityScore,
      },
      {
        'title': '경제성',
        'score': analysis.affordabilityScore,
        'reasons': analysis.affordabilityReason,
        'reliability': analysis.affordabilityReliabilityScore,
      },
      {
        'title': '인기도',
        'score': analysis.popularityScore,
        'reasons': analysis.popularityReason,
        'reliability': analysis.popularityReliabilityScore,
      },
      {
        'title': '시설 품질',
        'score': analysis.facilityScore,
        'reasons': analysis.facilityReason,
        'reliability': analysis.facilityReliabilityScore,
      },
    ];

    return BaseBottomSheet(
      title: '평가 상세 내용',
      showCloseButton: true,
      isDraggable: true,
      initialChildSize: 0.66, // Approximately 2/3 of the screen height
      minChildSize: 0.3,
      maxChildSize: 0.9,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...categories.map((category) {
            final reasons = category['reasons'] as List<String>;
            if (reasons.isEmpty) return const SizedBox.shrink();

            return Padding(
              padding: EdgeInsets.only(bottom: theme.spacing.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        category['title'] as String,
                        style: theme.typo.body1.copyWith(
                          color: theme.color.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: theme.spacing.small),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: theme.spacing.xSmall,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: theme.color.primary,
                          borderRadius: theme.shape.sm,
                        ),
                        child: Text(
                          (category['score'] as double).toStringAsFixed(1),
                          style: theme.typo.body2.copyWith(
                            color: theme.color.onPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.0,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '신뢰도: ${category['reliability']}%',
                        style: theme.typo.body2.copyWith(
                          color: theme.color.textSecondary,
                          fontSize: 10.0,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: theme.spacing.small),
                  ...reasons.map(
                    (reason) => Padding(
                      padding: EdgeInsets.only(bottom: theme.spacing.xSmall),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 3,
                            height: 3,
                            margin: EdgeInsets.only(
                              top: 6,
                              right: theme.spacing.small,
                            ),
                            decoration: BoxDecoration(
                              color: theme.color.textSecondary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              reason,
                              style: theme.typo.body2.copyWith(
                                color: theme.color.textSecondary,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          SizedBox(height: theme.spacing.large),
          SizedBox(
            width: double.infinity,
            child: Button(
              text: '확인',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}
