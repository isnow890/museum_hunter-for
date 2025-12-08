import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/dialogs/base_dialog.dart';
import '../../common/utils/recommendation_score_utils.dart';
import '../../mypage/models/child_profile.dart';
import '../../mypage/models/recommendation_scores.dart';
import '../../mypage/utils/avatar_utils.dart';

/// 자녀 1명의 상세 정보를 보여주는 다이얼로그
class ChildDetailDialog extends ConsumerWidget {
  const ChildDetailDialog({
    required this.child,
    required this.item,
    super.key,
  });

  final ChildProfile child;
  final ChildRecommendationItem? item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final score = item?.total ?? 0.0;
    final tier = RecommendationScoreUtils.getTierFromScore(score);
    final tierColor = RecommendationScoreUtils.getTierColor(theme, tier);
    final tierLabel = RecommendationScoreUtils.getTierLabel(tier);

    return BaseDialog(
      title: child.name,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 아바타 (크게)
          _buildAvatar(theme, score),
          SizedBox(height: theme.spacing.medium),

          // 추천 점수
          _buildScoreSection(theme, score, tierColor, tierLabel),
          SizedBox(height: theme.spacing.large),

          // 관심사 정보
          _buildInterestsSection(theme),
        ],
      ),
    );
  }

  Widget _buildAvatar(theme, double score) {
    final selected = child.selectedAvatar ?? '';
    final baseId = AvatarUtils.extractBaseIdFromPath(selected);
    String? avatarPath;

    if (baseId.isNotEmpty) {
      final recommendationPath = RecommendationScoreUtils.getAvatarByScore(
        baseId,
        score,
        child.gender,
      );

      if (recommendationPath != null) {
        avatarPath = recommendationPath;
      } else {
        avatarPath = AvatarUtils.getAvatarByScoreStrict(baseId, score);
      }
    }

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: avatarPath != null && avatarPath.isNotEmpty
            ? Image.asset(
                avatarPath,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildFallbackAvatar(theme),
              )
            : _buildFallbackAvatar(theme),
      ),
    );
  }

  Widget _buildFallbackAvatar(theme) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.person, size: 40),
    );
  }

  Widget _buildScoreSection(
    theme,
    double score,
    Color tierColor,
    String tierLabel,
  ) {
    return Container(
      padding: EdgeInsets.all(theme.spacing.medium),
      decoration: BoxDecoration(
        color: theme.color.hintBackground,
        borderRadius: theme.shape.md,
      ),
      child: Column(
        children: [
          Text(
            '추천 점수',
            style: theme.typo.body2.copyWith(
              color: theme.color.textSecondary,
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                score.toStringAsFixed(1),
                style: theme.typo.headline4.copyWith(
                  color: tierColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ' / 100',
                style: theme.typo.body1.copyWith(
                  color: theme.color.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: theme.spacing.small),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.small,
              vertical: theme.spacing.extraSmall,
            ),
            decoration: BoxDecoration(
              color: tierColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              tierLabel,
              style: theme.typo.body2.copyWith(
                color: tierColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestsSection(theme) {
    // 관심사 점수가 높은 것들만 추출 (5.0 이상)
    final interests = <MapEntry<String, double>>[];

    if (child.interestDinosaur >= 5.0) {
      interests.add(MapEntry('dinosaur', child.interestDinosaur));
    }
    if (child.interestSpace >= 5.0) {
      interests.add(MapEntry('space', child.interestSpace));
    }
    if (child.interestAnimals >= 5.0) {
      interests.add(MapEntry('animals', child.interestAnimals));
    }
    if (child.interestMarine >= 5.0) {
      interests.add(MapEntry('marine', child.interestMarine));
    }
    if (child.interestArt >= 5.0) {
      interests.add(MapEntry('art', child.interestArt));
    }
    if (child.interestCrafts >= 5.0) {
      interests.add(MapEntry('crafts', child.interestCrafts));
    }
    if (child.interestHistory >= 5.0) {
      interests.add(MapEntry('history', child.interestHistory));
    }
    if (child.interestScience >= 5.0) {
      interests.add(MapEntry('science', child.interestScience));
    }
    if (child.interestSports >= 5.0) {
      interests.add(MapEntry('sports', child.interestSports));
    }

    // 점수 높은 순으로 정렬
    interests.sort((a, b) => b.value.compareTo(a.value));

    if (interests.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '주요 관심사',
          style: theme.typo.subtitle2.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: theme.spacing.small),
        Wrap(
          spacing: theme.spacing.small,
          runSpacing: theme.spacing.small,
          children: interests.map((interest) {
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.small,
                vertical: theme.spacing.extraSmall,
              ),
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _getInterestLabel(interest.key),
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _getInterestLabel(String interest) {
    const interestMap = {
      'dinosaur': '공룡',
      'space': '우주',
      'animals': '동물',
      'marine': '바다',
      'art': '미술',
      'crafts': '만들기',
      'history': '역사',
      'science': '과학',
      'sports': '스포츠',
    };
    return interestMap[interest] ?? interest;
  }

  /// 다이얼로그 표시 헬퍼 함수
  static Future<void> show(
    BuildContext context, {
    required ChildProfile child,
    required ChildRecommendationItem? item,
  }) {
    return showDialog(
      context: context,
      builder: (context) => ChildDetailDialog(
        child: child,
        item: item,
      ),
    );
  }
}
