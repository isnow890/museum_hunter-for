import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../gen/assets.gen.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../common/models/distance_range.dart';
import '../../../common/providers/distance_range_provider.dart';
import '../../../common/widgets/distance_range_bottom_sheet.dart';
import '../../../common/widgets/weather_greeting_section.dart';
import '../../../finder/providers/selected_region_notifier_provider.dart';
import '../../../region/widgets/region_selector_widget.dart';
import 'dashboard_sections.dart';
import 'middle_information_banner.dart';
import 'recommendation_highlight_section.dart';

class DashboardContentSliver extends ConsumerWidget {
  const DashboardContentSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = ref.watch(
      themeServiceProvider.select((theme) => theme.spacing),
    );

    return SliverList(
      delegate: SliverChildListDelegate([
        const RepaintBoundary(child: _RegionSelectorSection()),
        SizedBox(height: spacing.medium),
        const RepaintBoundary(child: WeatherGreetingSection()),
        SizedBox(height: spacing.extraLarge),
        const RepaintBoundary(child: RecommendationHighlightSection()),
        SizedBox(height: spacing.extraLarge),
        const RepaintBoundary(child: NearbyAttractionsSection()),
        SizedBox(height: spacing.extraLarge),
        const RepaintBoundary(child: NearbyFestivalsSection()),
        SizedBox(height: spacing.extraLarge),
        const RepaintBoundary(child: ChildLibrarySection()),
        SizedBox(height: spacing.extraLarge),
        const RepaintBoundary(child: VisitedPlacesSection()),
        SizedBox(height: spacing.extraLarge),
        const RepaintBoundary(child: FavoritePlacesSection()),
        SizedBox(height: spacing.extraLarge),
      ]),
    );
  }
}

class _RegionSelectorSection extends ConsumerWidget {
  const _RegionSelectorSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final regionState = ref.watch(selectedRegionNotifierProvider);
    final distanceRange = ref.watch(dashboardDistanceRangeProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: regionState.when(
                data: (_) => _buildLoaded(theme),
                loading: () => _buildLoading(theme),
                error: (_, __) => _buildError(theme),
              ),
            ),
          ),
          InkWell(
            onTap: () => _showDistanceBottomSheet(context, ref, distanceRange),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.medium,
                vertical: theme.spacing.small,
              ),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    Assets.images.states.current.path,
                    width: 25,
                    height: 25,
                  ),

                  Text(
                    distanceRange.label,
                    style: theme.typo.body1.copyWith(
                      color: theme.color.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: theme.spacing.extraSmall),
                  Icon(
                    Icons.arrow_drop_down,
                    size: 20,
                    color: theme.color.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoaded(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: theme.spacing.small),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            const RegionSelectorWidget(isSmallTitle: false, showIcon: true),
            SizedBox(width: theme.spacing.small),
          ],
        ),
      ],
    );
  }

  Widget _buildLoading(AppTheme theme) {
    return AppSkeletonizer(
      enabled: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Icon(Icons.location_on, size: 18, color: theme.color.hintBackground),
          SizedBox(width: theme.spacing.small),
          Text(
            '지역 로딩 중',
            style: theme.typo.headline5.copyWith(
              color: theme.color.hintBackground,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(AppTheme theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        const RegionSelectorWidget(isSmallTitle: false, showIcon: true),
        SizedBox(width: theme.spacing.small),
        Text(
          '지역 정보를 불러오지 못했습니다',
          style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
        ),
      ],
    );
  }

  void _showDistanceBottomSheet(
    BuildContext context,
    WidgetRef ref,
    DistanceRange currentRange,
  ) {
    showDistanceRangeBottomSheet(
      context,
      currentRange: currentRange,
      onSelected: (range) {
        ref.read(dashboardDistanceRangeProvider.notifier).setRange(range);
      },
    );
  }
}

class DashboardNoticeSliver extends ConsumerWidget {
  const DashboardNoticeSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final shouldRender = constraints.remainingPaintExtent > 0;
        if (!shouldRender) {
          return SliverToBoxAdapter(
            child: SizedBox(height: theme.spacing.extraLarge),
          );
        }

        return SliverList(
          delegate: SliverChildListDelegate([
            Padding(
              padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '오늘의 공지사항',
                    style: theme.typo.headline6.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: theme.spacing.medium),
                  const MiddleInformationBanner(writingType: 'notice'),
                  SizedBox(height: theme.spacing.large),
                ],
              ),
            ),
            SizedBox(height: theme.spacing.extraLarge),
          ]),
        );
      },
    );
  }
}
