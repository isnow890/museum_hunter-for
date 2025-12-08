import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../curation/services/recommendation_calculation_service.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/base/app_card.dart';
import '../../mypage/providers/child_profile_provider.dart';
import '../../mypage/utils/avatar_utils.dart';
import '../../mypage/models/recommendation_scores.dart';
import '../models/ai_analysis.dart';
import '../../common/utils/recommendation_score_utils.dart';
import '../../common/widgets/recommendation_score_widget.dart';

class AiAnalysisRecommendationCard extends ConsumerWidget {
  final PlaceAiAnalysis aiAnalysis;

  const AiAnalysisRecommendationCard({super.key, required this.aiAnalysis});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final children = ref.watch(childProfileNotifierProvider);

    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    final recommendationScores =
        RecommendationCalculationService.calculatePlaceRecommendationFromAnalysis(
          children,
          aiAnalysis,
        );

    return AppCard(
      type: AppCardType.primary,
      padding: EdgeInsets.all(theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(theme),
          SizedBox(height: theme.spacing.medium),
          _buildDescription(theme),
          SizedBox(height: theme.spacing.large),
          _buildChildScoreList(theme, recommendationScores),
        ],
      ),
    );
  }

  Widget _buildHeader(AppTheme theme) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '우리 아이 추천점수',
            style: theme.typo.headline6.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescription(AppTheme theme) {
    return Text(
      '등록된 아이들의 나이, 관심사를 기반으로 산출된 추천 점수입니다.',
      style: theme.typo.body2.copyWith(color: theme.color.textTertiary),
    );
  }

  Widget _buildChildScoreList(AppTheme theme, RecommendationScores recommendationScores) {
    return Column(
      children: recommendationScores.perChild.map((child) {
        return Padding(
          padding: EdgeInsets.only(bottom: theme.spacing.medium),
          child: _buildChildScoreItem(child, theme),
        );
      }).toList(),
    );
  }

  Widget _buildChildScoreItem(ChildRecommendationItem child, AppTheme theme) {
    // 아바타 이미지 경로 계산 (reservation_card와 동일한 로직)
    final selected = child.selectedAvatar ?? '';
    final baseId = AvatarUtils.extractBaseIdFromPath(selected);
    String? avatarPath;

    if (baseId.isNotEmpty) {
      final score = child.total;
      // RecommendationScoreUtils를 사용해서 아바타 경로 계산
      final recommendationPath = RecommendationScoreUtils.getAvatarByScore(
        baseId,
        score,
        null,
      );
      if (recommendationPath != null) {
        avatarPath = recommendationPath;
      } else {
        // 최고/좋음인 경우 기존 로직 사용
        avatarPath = AvatarUtils.getAvatarByScoreStrict(baseId, score);
      }
    }

    Widget avatarWidget;
    if (avatarPath != null && avatarPath.isNotEmpty) {
      avatarWidget = ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          avatarPath,
          width: 32,
          height: 32,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return CircleAvatar(
              radius: 16,
              backgroundColor: theme.color.hintBackground,
              child: Icon(
                Icons.child_care,
                color: theme.color.textSecondary,
                size: 16,
              ),
            );
          },
        ),
      );
    } else {
      avatarWidget = CircleAvatar(
        radius: 16,
        backgroundColor: theme.color.hintBackground,
        child: Icon(
          Icons.child_care,
          color: theme.color.textSecondary,
          size: 16,
        ),
      );
    }

    return Row(
      children: [
        avatarWidget,
        SizedBox(width: theme.spacing.medium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                child.childName,
                style: theme.typo.subtitle2.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.color.textPrimary,
                ),
              ),
            ],
          ),
        ),
        RecommendationScoreWidget(score: child.total, theme: theme),
      ],
    );
  }
}
