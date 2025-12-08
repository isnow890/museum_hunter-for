import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/base/app_card.dart';

class AgeRecommendationRow extends ConsumerWidget {
  final int from;
  final int to;
  const AgeRecommendationRow({super.key, required this.from, required this.to});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return AppCard(
      type: AppCardType.primary,
      padding: EdgeInsets.all(theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '추천 연령',
            style: theme.typo.headline6.copyWith(
              color: theme.color.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            '${from}세 ~ ${to}세',
            style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
          ),
        ],
      ),
    );
  }
}

class TargetChildrenChips extends ConsumerWidget {
  final List<String> items;
  const TargetChildrenChips({super.key, required this.items});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return AppCard(
      type: AppCardType.primary,
      padding: EdgeInsets.all(theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '대상 어린이',
            style: theme.typo.headline6.copyWith(
              color: theme.color.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Wrap(
            spacing: theme.spacing.small,
            runSpacing: theme.spacing.xSmall,
            children: items
                .map(
                  (item) => Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: theme.spacing.small,
                      vertical: theme.spacing.xSmall,
                    ),
                    decoration: BoxDecoration(
                      color: theme.color.cardBackground,
                      borderRadius: theme.shape.sm,
                      border: Border.all(
                        color: theme.color.borderColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      item,
                      style: theme.typo.body1.copyWith(
                        color: theme.color.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class HashTagChips extends ConsumerWidget {
  final List<String> items;
  const HashTagChips({super.key, required this.items});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '해시태그',
          style: theme.typo.headline6.copyWith(
            color: theme.color.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: theme.spacing.small),
        Wrap(
          spacing: theme.spacing.small,
          runSpacing: theme.spacing.xSmall,
          children: items
              .map(
                (item) => Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: theme.spacing.small,
                    vertical: theme.spacing.xSmall,
                  ),
                  decoration: BoxDecoration(
                    color: theme.color.cardBackground,
                    borderRadius: theme.shape.sm,
                    border: Border.all(
                      color: theme.color.borderColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    '#$item',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.textSecondary,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class FeaturesBlock extends ConsumerWidget {
  final String text;
  const FeaturesBlock({super.key, required this.text});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '특별한 점',
            style: theme.typo.headline6.copyWith(
              color: theme.color.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.medium,
              vertical: theme.spacing.medium,
            ),
            decoration: BoxDecoration(
              color: theme.color.cardBackground,
              borderRadius: theme.shape.md,
              border: Border.all(
                color: theme.color.borderColor.withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              text,
              style: theme.typo.body1.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class VisitingTipsList extends ConsumerWidget {
  final List<String> items;
  const VisitingTipsList({super.key, required this.items});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '방문 팁',
            style: theme.typo.headline6.copyWith(
              color: theme.color.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.medium,
              vertical: theme.spacing.medium,
            ),
            decoration: BoxDecoration(
              color: theme.color.cardBackground,
              borderRadius: theme.shape.md,
              border: Border.all(
                color: theme.color.borderColor.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...items.map(
                  (tip) => Padding(
                    padding: EdgeInsets.only(bottom: theme.spacing.xSmall),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 4,
                          height: 4,
                          margin: EdgeInsets.only(
                            top: 8,
                            right: theme.spacing.small,
                          ),
                          decoration: BoxDecoration(
                            color: theme.color.textSecondary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            tip,
                            style: theme.typo.body1.copyWith(
                              color: theme.color.textPrimary,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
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

class DisclaimerCard extends ConsumerWidget {
  const DisclaimerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Container(
        padding: EdgeInsets.all(theme.spacing.medium),
        decoration: BoxDecoration(
          color: theme.color.warning.withValues(alpha: 0.05),
          borderRadius: theme.shape.md,
          border: Border.all(color: theme.color.warning.withValues(alpha: 0.2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: theme.color.warning, size: 20),
            SizedBox(width: theme.spacing.small),
            Expanded(
              child: Text(
                'AI 분석 결과는 참고용으로만 활용해 주세요. 실제 방문 시 상황이 다를 수 있습니다.',
                style: theme.typo.body2.copyWith(
                  color: theme.color.warning,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
