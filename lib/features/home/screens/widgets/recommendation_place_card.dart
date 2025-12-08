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

/// 추천 장소 리스트에서 사용하는 카드 위젯.
class RecommendationPlaceCard extends ConsumerWidget {
  const RecommendationPlaceCard({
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
    final color = RecommendationScoreUtils.getTierColor(theme, tier);
    final label = RecommendationScoreUtils.getTierLabel(tier);

    return GestureDetector(
      onTap: () {
        onTap?.call();
        context.pushNamed(
          DetailsScreen.routeName,
          pathParameters: {'placeNo': place.placeNo.toString()},
        );
      },
      child: SizedBox(
        width: 220,
        child: AppCard(
          type: AppCardType.outlined,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardHero(place: place, theme: theme, onChildTap: onChildTap),
              Padding(
                padding: EdgeInsets.all(theme.spacing.medium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlaceTypeIconText(
                      placeType: place.placeType,
                      iconSize: 16,
                      gap: 4,
                      textStyle: theme.typo.body2.copyWith(
                        color: theme.color.textSecondary,
                      ),
                    ),
                    if (place.aiAnalysis?.oneWord != null) ...[
                      SizedBox(height: theme.spacing.extraSmall),
                      Text(
                        place.aiAnalysis!.oneWord!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typo.body2.copyWith(
                          color: theme.color.textSecondary,
                        ),
                      ),
                    ],
                    SizedBox(height: theme.spacing.extraSmall),
                    Text(
                      place.placeName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typo.subtitle1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: theme.spacing.small),
                    Text(
                      '${place.distanceKm.toStringAsFixed(1)}km · ${place.shortAddress}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typo.body2.copyWith(
                        color: theme.color.textSecondary,
                      ),
                    ),
                    SizedBox(height: theme.spacing.small),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: theme.spacing.small,
                        vertical: theme.spacing.extraSmall,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: theme.shape.sm,
                      ),
                      child: Text(
                        label,
                        style: theme.typo.body2.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardHero extends StatelessWidget {
  const _CardHero({required this.place, required this.theme, this.onChildTap});

  final RecommendationPlace place;
  final AppTheme theme;
  final ChildRecommendationTapCallback? onChildTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = theme.shape.md;

    return SizedBox(
      height: 140,
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: borderRadius.topLeft,
          topRight: borderRadius.topRight,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomCachedNetworkImageWidget(
              imageUrl: place.imageUrl ?? '',
              fit: BoxFit.cover,
              fallbackAsset: 'assets/images/place_holders/place_place_holder.png',
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(0, 0, 0, 0.05),
                    Color.fromRGBO(0, 0, 0, 0.4),
                    Color.fromRGBO(0, 0, 0, 0.75),
                  ],
                  stops: [0.0, 0.55, 1.0],
                ),
              ),
            ),
            Positioned(
              right: theme.spacing.small,
              bottom: theme.spacing.small,
              child: ChildRecommendationOverlay(
                scores: place.recommendationScores,
                onChildTap: onChildTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
