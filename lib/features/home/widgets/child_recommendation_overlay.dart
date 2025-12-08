import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/providers/auth_notifier_provider.dart';
import '../../mypage/models/child_profile.dart';
import '../../mypage/models/recommendation_scores.dart';
import '../../mypage/providers/child_profile_provider.dart';
import '../../mypage/utils/avatar_utils.dart';
import '../../common/utils/recommendation_score_utils.dart';
import '../../common/widgets/recommendation_score_widget.dart';

typedef ChildRecommendationTapCallback =
    void Function(ChildProfile profile, ChildRecommendationItem? item);

/// 자녀 추천 점수를 아바타와 함께 간단히 표시하는 공통 위젯.
class ChildRecommendationOverlay extends ConsumerWidget {
  const ChildRecommendationOverlay({
    required this.scores,
    this.maxChildren = 4,
    this.onChildTap,
    this.isHorizontal = false,
    super.key,
  });

  final RecommendationScores? scores;
  final int maxChildren;
  final ChildRecommendationTapCallback? onChildTap;
  final bool isHorizontal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.watch(authNotifierProvider).valueOrNull == true;
    if (!isLoggedIn || scores == null) {
      return const SizedBox.shrink();
    }

    final children = ref.watch(childProfileNotifierProvider);

    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = ref.watch(themeServiceProvider);
    final scoreByChildId = _buildScoreMap(scores!);
    final itemByChildId = {
      for (final item in scores!.perChild) item.childId: item,
    };
    final display = children.take(maxChildren).toList();

    if (display.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: display
          .map(
            (child) => _ChildAvatarWithScore(
              child: child,
              item: itemByChildId[child.id ?? -1],
              score: scoreByChildId[child.id ?? -1] ?? 0,
              theme: theme,
              onTap: onChildTap,
              isHorizontal: isHorizontal,
            ),
          )
          .toList(),
    );
  }

  Map<int, double> _buildScoreMap(RecommendationScores scores) {
    final result = <int, double>{};
    for (final item in scores.perChild) {
      result[item.childId] = item.total;
    }
    return result;
  }
}

class _ChildAvatarWithScore extends StatelessWidget {
  const _ChildAvatarWithScore({
    required this.child,
    required this.item,
    required this.score,
    required this.theme,
    this.onTap,
    this.isHorizontal = false,
  });

  final ChildProfile child;
  final ChildRecommendationItem? item;
  final double score;
  final AppTheme theme;
  final ChildRecommendationTapCallback? onTap;
  final bool isHorizontal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: GestureDetector(
        onTap: onTap == null ? null : () => onTap!(child, item),
        behavior: HitTestBehavior.opaque,
        child: isHorizontal
            ? Container(
                padding: const EdgeInsets.only(
                  right: 8,
                  top: 2,
                  bottom: 2,
                  left: 2,
                ),
                decoration: BoxDecoration(
                  color: theme.color.hintBackground.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: theme.color.hintBackground,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildAvatar(),
                    const SizedBox(width: 6),
                    RecommendationScoreWidget(score: score, theme: theme),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildAvatar(),
                  RecommendationScoreWidget(score: score, theme: theme),
                ],
              ),
      ),
    );
  }

  Widget _buildAvatar() {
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

    if (avatarPath != null && avatarPath.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          avatarPath,
          width: 28,
          height: 28,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildFallbackAvatar(),
        ),
      );
    }

    return _buildFallbackAvatar();
  }

  Widget _buildFallbackAvatar() {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.person, size: 14),
    );
  }
}
