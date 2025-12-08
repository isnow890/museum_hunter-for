import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/common/unified_pill_widget.dart';
import '../../auth/providers/auth_notifier_provider.dart';
import '../../mypage/models/recommendation_scores.dart';

/// 홈 화면 장소 카드 하단에 표시되는 자녀별 추천 점수 섹션
///
/// 로그인된 사용자이고 AI 분석 데이터가 있을 때 클라이언트에서 추천 점수를 계산하여 표시합니다.
/// 각 자녀의 이름과 점수를 이모지 아바타와 함께 칩 형태로 보여줍니다.
class ChildRecommendationSection extends ConsumerWidget {
  const ChildRecommendationSection({required this.scores, super.key});

  /// 추천 점수 데이터
  final RecommendationScores? scores;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 로그인 상태 확인
    final isLoggedIn =
        ref.watch(authNotifierProvider).valueOrNull == true;
    final recommendationScores = scores;

    if (!isLoggedIn || recommendationScores == null) {
      return const SizedBox.shrink();
    }

    final theme = ref.watch(themeServiceProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: theme.spacing.small,
        right: theme.spacing.small,
        top: theme.spacing.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 전체 점수 표시
          if (recommendationScores.overall > 0) ...[
            Text(
              '추천 점수: ${recommendationScores.overall.toStringAsFixed(1)}점',
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: theme.spacing.extraSmall),
          ],

          // 자녀별 점수 칩들
          if (recommendationScores.perChild.isNotEmpty)
            Wrap(
              spacing: theme.spacing.extraSmall,
              runSpacing: theme.spacing.extraSmall,
              children: recommendationScores.perChild
                  .where((child) => child.total > 0) // 0점인 경우 제외
                  .map((child) => _buildChildScoreChip(theme, child))
                  .toList(),
            ),
        ],
      ),
    );
  }

  /// 개별 자녀의 점수 칩을 생성합니다
  Widget _buildChildScoreChip(AppTheme theme, ChildRecommendationItem child) {
    // 점수에 따른 색상 결정
    Color getScoreColor(double score) {
      if (score >= 80) return Colors.green;
      if (score >= 60) return Colors.orange;
      return theme.color.textSecondary;
    }

    // 이모지 아바타 (기존 로직과 동일)
    String getChildEmoji(ChildRecommendationItem child) {
      if (child.selectedAvatar != null && child.selectedAvatar!.isNotEmpty) {
        return child.selectedAvatar!;
      }
      if (child.avatarUrl != null && child.avatarUrl!.isNotEmpty) {
        return child.avatarUrl!;
      }
      // 기본값으로 😊 사용
      return '😊';
    }

    final scoreColor = getScoreColor(child.total);
    final emoji = getChildEmoji(child);
    final chipText =
        '$emoji ${child.childName} ${child.total.toStringAsFixed(0)}점';

    return UnifiedPillWidget.basic(
      text: chipText,
      backgroundColor: scoreColor.withValues(alpha: 0.12),
      textColor: scoreColor,
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.small,
        vertical: theme.spacing.extraSmall - 1,
      ),
      borderRadius: theme.spacing.small.toDouble(),
    );
  }
}
