import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/providers/auth_notifier_provider.dart';
import '../../common/utils/recommendation_score_utils.dart';
import '../../mypage/models/child_profile.dart';
import '../../mypage/models/recommendation_scores.dart';
import '../../mypage/providers/child_profile_provider.dart';
import '../../mypage/utils/avatar_utils.dart';
import 'child_detail_dialog.dart';

typedef ChildRecommendationTapCallback =
    void Function(ChildProfile profile, ChildRecommendationItem? item);

/// 적응형 자녀 추천 점수 오버레이 위젯
/// 자녀 수에 따라 레이아웃이 자동으로 조정됩니다:
/// - 1명: 56×56px 크게
/// - 2명: 40×40px 좌우 배치
/// - 3명: 32×32px 1+2 배치
/// - 4명: 28×28px 2×2 그리드
class ChildRecommendationOverlayAdaptive extends ConsumerWidget {
  const ChildRecommendationOverlayAdaptive({
    required this.scores,
    this.maxChildren = 4,
    this.onChildTap,
    super.key,
  });

  final RecommendationScores? scores;
  final int maxChildren;
  final ChildRecommendationTapCallback? onChildTap;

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
    final itemByChildId = {
      for (final item in scores!.perChild) item.childId: item,
    };
    final display = children.take(maxChildren).toList();

    if (display.isEmpty) {
      return const SizedBox.shrink();
    }

    // 평균 점수 계산
    final avgScore = scores!.perChild.isEmpty
        ? 0.0
        : scores!.perChild.map((c) => c.total).reduce((a, b) => a + b) /
              scores!.perChild.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildAdaptiveAvatarLayout(context, theme, display, itemByChildId),
        const SizedBox(height: 4),
        _buildAverageScoreLabel(theme, avgScore),
      ],
    );
  }

  Widget _buildAdaptiveAvatarLayout(
    BuildContext context,
    AppTheme theme,
    List<ChildProfile> children,
    Map<int, ChildRecommendationItem> itemByChildId,
  ) {
    switch (children.length) {
      case 1:
        return _build1ChildLayout(context, theme, children, itemByChildId);
      case 2:
        return _build2ChildrenLayout(context, theme, children, itemByChildId);
      case 3:
        return _build3ChildrenLayout(context, theme, children, itemByChildId);
      case 4:
        return _build4ChildrenLayout(context, theme, children, itemByChildId);
      default:
        return const SizedBox.shrink();
    }
  }

  // 1명: 중앙 크게 (56×56)
  Widget _build1ChildLayout(
    BuildContext context,
    AppTheme theme,
    List<ChildProfile> children,
    Map<int, ChildRecommendationItem> itemByChildId,
  ) {
    return GestureDetector(
      onTap: () => _showChildDetail(context, children[0], itemByChildId),
      child: _buildAvatar(
        theme,
        children[0],
        itemByChildId[children[0].id ?? -1]?.total ?? 0.0,
        size: 56,
      ),
    );
  }

  // 2명: 좌우 배치 (각 40×40)
  Widget _build2ChildrenLayout(
    BuildContext context,
    AppTheme theme,
    List<ChildProfile> children,
    Map<int, ChildRecommendationItem> itemByChildId,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => _showChildDetail(context, children[0], itemByChildId),
          child: _buildAvatar(
            theme,
            children[0],
            itemByChildId[children[0].id ?? -1]?.total ?? 0.0,
            size: 40,
          ),
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: () => _showChildDetail(context, children[1], itemByChildId),
          child: _buildAvatar(
            theme,
            children[1],
            itemByChildId[children[1].id ?? -1]?.total ?? 0.0,
            size: 40,
          ),
        ),
      ],
    );
  }

  // 3명: 위 1개, 아래 2개 (각 32×32)
  Widget _build3ChildrenLayout(
    BuildContext context,
    AppTheme theme,
    List<ChildProfile> children,
    Map<int, ChildRecommendationItem> itemByChildId,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => _showChildDetail(context, children[0], itemByChildId),
          child: _buildAvatar(
            theme,
            children[0],
            itemByChildId[children[0].id ?? -1]?.total ?? 0.0,
            size: 32,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () =>
                  _showChildDetail(context, children[1], itemByChildId),
              child: _buildAvatar(
                theme,
                children[1],
                itemByChildId[children[1].id ?? -1]?.total ?? 0.0,
                size: 32,
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () =>
                  _showChildDetail(context, children[2], itemByChildId),
              child: _buildAvatar(
                theme,
                children[2],
                itemByChildId[children[2].id ?? -1]?.total ?? 0.0,
                size: 32,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 4명: 2×2 그리드 (각 28×28)
  Widget _build4ChildrenLayout(
    BuildContext context,
    AppTheme theme,
    List<ChildProfile> children,
    Map<int, ChildRecommendationItem> itemByChildId,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () =>
                  _showChildDetail(context, children[0], itemByChildId),
              child: _buildAvatar(
                theme,
                children[0],
                itemByChildId[children[0].id ?? -1]?.total ?? 0.0,
                size: 28,
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () =>
                  _showChildDetail(context, children[1], itemByChildId),
              child: _buildAvatar(
                theme,
                children[1],
                itemByChildId[children[1].id ?? -1]?.total ?? 0.0,
                size: 28,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () =>
                  _showChildDetail(context, children[2], itemByChildId),
              child: _buildAvatar(
                theme,
                children[2],
                itemByChildId[children[2].id ?? -1]?.total ?? 0.0,
                size: 28,
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () =>
                  _showChildDetail(context, children[3], itemByChildId),
              child: _buildAvatar(
                theme,
                children[3],
                itemByChildId[children[3].id ?? -1]?.total ?? 0.0,
                size: 28,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAvatar(
    AppTheme theme,
    ChildProfile child,
    double score, {
    required double size,
  }) {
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: avatarPath != null && avatarPath.isNotEmpty
          ? Image.asset(
              avatarPath,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _buildFallbackAvatar(theme, size),
            )
          : _buildFallbackAvatar(theme, size),
    );
  }

  Widget _buildFallbackAvatar(AppTheme theme, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person, size: size * 0.5),
    );
  }

  Widget _buildAverageScoreLabel(AppTheme theme, double avgScore) {
    final tier = RecommendationScoreUtils.getTierFromScore(avgScore);
    final color = RecommendationScoreUtils.getTierColor(theme, tier);
    final label = RecommendationScoreUtils.getTierLabel(tier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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

  void _showChildDetail(
    BuildContext context,
    ChildProfile child,
    Map<int, ChildRecommendationItem> itemByChildId,
  ) {
    final item = itemByChildId[child.id ?? -1];

    // onChildTap 콜백 호출
    onChildTap?.call(child, item);

    // 다이얼로그 표시
    ChildDetailDialog.show(context, child: child, item: item);
  }
}
