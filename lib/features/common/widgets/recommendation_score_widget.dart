import 'package:flutter/material.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../utils/recommendation_score_utils.dart';

/// 추천 점수를 표시하는 공통 위젯
/// reservation_card와 AI 분석 탭에서 동일하게 사용
class RecommendationScoreWidget extends StatelessWidget {
  final double score;
  final AppTheme theme;

  const RecommendationScoreWidget({
    super.key,
    required this.score,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final tier = RecommendationScoreUtils.getTierFromScore(score);
    final color = RecommendationScoreUtils.getTierColor(theme, tier);
    final label = RecommendationScoreUtils.getTierLabel(tier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.typo.body2.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}