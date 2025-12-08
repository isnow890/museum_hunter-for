import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../common/utils/recommendation_score_utils.dart';
import '../../../details/screens/details_screen.dart';
import '../../../places/ui/components/place_type_icon_text.dart';
import '../../models/dashboard_recommendation.dart';
import '../../widgets/child_recommendation_overlay.dart';

/// 맞춤 추천 하이라이트 섹션에서 사용하는 컴팩트 카드 위젯.
class CompactOverlayCard extends ConsumerWidget {
  const CompactOverlayCard({
    required this.place,
    this.onTap,
    this.onChildTap,
    super.key,
  });

  final RecommendationPlace place;
  final VoidCallback? onTap;
  final ChildRecommendationTapCallback? onChildTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final tier = RecommendationScoreUtils.getTierFromScore(
      place.recommendationScores.overall,
    );
    final tierColor = RecommendationScoreUtils.getTierColor(theme, tier);
    final tierLabel = RecommendationScoreUtils.getTierLabel(tier);

    return GestureDetector(
      onTap: () {
        onTap?.call();
        context.pushNamed(
          DetailsScreen.routeName,
          pathParameters: {'placeNo': place.placeNo.toString()},
        );
      },
      child: AppCard(
        type: AppCardType.primary,
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 200,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _BackgroundImage(imageUrl: place.imageUrl),
              _GradientOverlay(borderRadius: theme.shape.md),
              Positioned(
                top: 12,
                left: 12,
                child: _TopChips(
                  tierColor: tierColor,
                  tierLabel: tierLabel,
                  place: place,
                  theme: theme,
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: _BottomInfo(place: place, theme: theme),
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: ChildRecommendationOverlay(
                  scores: place.recommendationScores,
                  onChildTap: onChildTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackgroundImage extends StatelessWidget {
  const _BackgroundImage({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: CustomCachedNetworkImageWidget(
        imageUrl: imageUrl ?? '',
        fit: BoxFit.cover,
        fallbackAsset: 'assets/images/place_holders/place_place_holder.png',
      ),
    );
  }
}

class _GradientOverlay extends StatelessWidget {
  const _GradientOverlay({required this.borderRadius});

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromRGBO(0, 0, 0, 0.05),
            Color.fromRGBO(0, 0, 0, 0.45),
            Color.fromRGBO(0, 0, 0, 0.72),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}

class _TopChips extends StatelessWidget {
  const _TopChips({
    required this.tierColor,
    required this.tierLabel,
    required this.place,
    required this.theme,
  });

  final Color tierColor;
  final String tierLabel;
  final RecommendationPlace place;
  final AppTheme theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.extraSmall,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: theme.color.textPrimary.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.color.onPrimary.withValues(alpha: 0.18)),
          ),
          child: PlaceTypeIconText(
            placeType: place.placeType,
            iconSize: 14,
            gap: 4,
            textStyle: theme.typo.body2.copyWith(
              color: theme.color.onPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomInfo extends StatelessWidget {
  const _BottomInfo({required this.place, required this.theme});

  final RecommendationPlace place;
  final AppTheme theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // oneWord가 있을 경우 placeName 위에 표시
        if (place.aiAnalysis?.oneWord != null) ...[
          Text(
            place.aiAnalysis!.oneWord!,
            style: theme.typo.body1.copyWith(
              color: theme.color.onPrimary.withValues(alpha: 0.9),
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: theme.color.textPrimary.withValues(alpha: 0.4),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textScaler: TextScaler.noScaling,
          ),
          SizedBox(height: theme.spacing.extraSmall),
        ],
        Text(
          place.placeName,
          style: theme.typo.headline5.copyWith(
            color: theme.color.onPrimary,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: theme.color.textPrimary.withValues(alpha: 0.45),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
        ),
        SizedBox(height: theme.spacing.extraSmall),
        Text(
          '${place.shortAddress} · ${place.distanceKm.toStringAsFixed(1)}km',
          style: theme.typo.body2.copyWith(
            color: theme.color.onPrimary.withValues(alpha: 0.85),
            shadows: [
              Shadow(
                color: theme.color.textPrimary.withValues(alpha: 0.4),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
        ),
        SizedBox(height: theme.spacing.small * 1.5),
      ],
    );
  }
}
