import '../../../../../core/theme/foundation/app_theme.dart';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/ui/states/empty_state_widget.dart';
import '../../../../../features/common/models/distance_range.dart';
import '../../../../../features/common/providers/distance_range_provider.dart';
import '../../../../../features/common/widgets/distance_range_bottom_sheet.dart';
import '../../../../../features/common/widgets/horizontal_section_widget.dart';
import '../../../../../features/home/models/search_option_model.dart';
import '../../../../../features/home/providers/famous_places_provider.dart';
import '../../../../common/widgets/place/place_card.dart' as place_card;
import '../../../../../features/places/models/places.dart';
import '../../../../../features/tourism/models/enums.dart';
import '../../../../../features/tourism/models/tourism_nearby_view_data.dart';
import '../../../../../features/tourism/providers/nearby_tourism_by_location_provider.dart';
import '../../../../../features/tourism/screens/tourism_list_screen.dart';
import '../../../../../features/details/screens/details_screen.dart';
import 'category_models.dart';
import 'category_section.dart';
import 'tourism_map_view.dart';

class NearbyPlacesInfoTab extends ConsumerWidget {
  const NearbyPlacesInfoTab({required this.model, super.key});

  final FetchPlacesResponse model;

  static const _categoryConfigs = <CategoryConfig>[
    CategoryConfig(
      title: '🗺️ 주변 가볼만한 곳',
      category: TourMainCategory.attraction,
      emptyMessage: '주변에서 추천할 만한 장소를 찾지 못했어요.',
      listType: TourismListType.attraction,
    ),
    CategoryConfig(
      title: '🏄 주변 레저 & 액티비티',
      category: TourMainCategory.leisure,
      emptyMessage: '함께 즐길 수 있는 레저를 찾지 못했어요.',
      listType: TourismListType.leisure,
    ),
    CategoryConfig(
      title: '🎭 주변 문화/예술 공간',
      category: TourMainCategory.culture,
      emptyMessage: '근처 문화/예술 공간을 찾지 못했어요.',
      listType: TourismListType.culture,
    ),
    CategoryConfig(
      title: '🍽️ 주변 맛집 탐험',
      category: TourMainCategory.restaurant,
      emptyMessage: '주변 맛집 정보를 불러오지 못했어요.',
      listType: TourismListType.restaurant,
    ),
    CategoryConfig(
      title: '🎪 주변 축제/행사',
      category: TourMainCategory.festival,
      useCarousel: true,
      emptyMessage: '주변에서 진행 중인 축제가 없어요.',
      listType: TourismListType.festival,
      noPadding: true,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final distanceRange = ref.watch(nearbyDistanceRangeProvider);
    final hasValidLocation =
        model.latitude.isFinite && model.longitude.isFinite;

    final sectionStates = _buildSectionStates(ref, distanceRange);
    final aggregatedItems = _aggregateItems(sectionStates);

    return Container(
      color: theme.color.onSurface,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: theme.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDistanceSelector(context, ref, theme, distanceRange),
            SizedBox(height: theme.spacing.medium),
            _buildMapSection(theme, hasValidLocation, aggregatedItems),
            SizedBox(height: theme.spacing.extraLarge),
            _buildCategorySections(context, theme, sectionStates),
            _buildFamousPlacesSection(context, ref, theme),
            SizedBox(height: theme.spacing.extraLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildDistanceSelector(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    DistanceRange currentRange,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '검색 범위',
            style: theme.typo.body1.copyWith(
              color: theme.color.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          InkWell(
            onTap: () => _showDistanceBottomSheet(context, ref, currentRange),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.medium,
                vertical: theme.spacing.small,
              ),
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.radar, size: 16, color: theme.color.primary),
                  SizedBox(width: theme.spacing.small),
                  Text(
                    currentRange.label,
                    style: theme.typo.body2.copyWith(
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

  void _showDistanceBottomSheet(
    BuildContext context,
    WidgetRef ref,
    DistanceRange currentRange,
  ) {
    showDistanceRangeBottomSheet(
      context,
      currentRange: currentRange,
      onSelected: (range) {
        ref.read(nearbyDistanceRangeProvider.notifier).setRange(range);
      },
    );
  }

  List<CategorySectionState> _buildSectionStates(
    WidgetRef ref,
    DistanceRange distanceRange,
  ) {
    return _categoryConfigs.map((config) {
      final provider = nearbyTourismByLocationProvider(
        latitude: model.latitude,
        longitude: model.longitude,
        category: config.category,
        radius: distanceRange.meters,
      );
      return CategorySectionState(
        config: config,
        provider: provider,
        value: ref.watch(provider),
      );
    }).toList();
  }

  List<TourismNearbyViewData> _aggregateItems(
    List<CategorySectionState> sectionStates,
  ) {
    final aggregatedItems = <TourismNearbyViewData>[];
    final seenIds = HashSet<String>();

    for (final state in sectionStates) {
      final list = state.value.asData?.value ?? const <TourismNearbyViewData>[];
      for (final item in list) {
        if (item.latitude == null || item.longitude == null) continue;
        if (seenIds.add(item.contentId)) {
          aggregatedItems.add(item);
        }
      }
    }
    return aggregatedItems;
  }

  Widget _buildMapSection(
    AppTheme theme,
    bool hasValidLocation,
    List<TourismNearbyViewData> aggregatedItems,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: !hasValidLocation
          ? const EmptyStateWidget(
              message: '위치 정보를 찾을 수 없어요',
              description: '지도를 표시하지 못했어요.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TourismMapView(
                  centerLatitude: model.latitude,
                  centerLongitude: model.longitude,
                  centerTitle: model.placeName,
                  centerPlaceType: model.placeType,
                  items: aggregatedItems,
                  initialCameraLatitude: model.latitude,
                  initialCameraLongitude: model.longitude,
                ),
                SizedBox(height: theme.spacing.small),
                Text(
                  '거리 기준: ${model.placeName}',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.textSecondary,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildCategorySections(
    BuildContext context,
    AppTheme theme,
    List<CategorySectionState> sectionStates,
  ) {
    return Column(
      children: [
        for (var i = 0; i < _categoryConfigs.length; i++) ...[
          CategorySection(
            theme: theme,
            sectionState: sectionStates[i],
            onViewMore: sectionStates[i].config.listType == null
                ? null
                : () => _navigateToTourismList(context, sectionStates[i]),
          ),
          SizedBox(height: theme.spacing.extraLarge),
        ],
      ],
    );
  }

  void _navigateToTourismList(
    BuildContext context,
    CategorySectionState sectionState,
  ) {
    context.pushNamed(
      TourismListScreen.routeName,
      queryParameters: {
        'type': sectionState.config.listType!.queryValue,
        'latitude': model.latitude.toString(),
        'longitude': model.longitude.toString(),
        'baseLocationName': model.placeName,
      },
    );
  }

  Widget _buildFamousPlacesSection(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: HorizontalSectionWidget<FetchPlacesResponse>(
        title: '즐겨찾기 많이 한 장소',
        items: ref.watch(famousPlacesProvider(SortBy.favorite)),
        onViewMorePressed: null,
        itemBuilder: (place, index) => place_card.PlaceCard(
          museumName: place.placeName,
          imageUrl: place.imageUrl ?? '',
          shortAddress: place.shortAddress,
          onTap: () {
            context.pushNamed(
              DetailsScreen.routeName,
              pathParameters: {'placeNo': place.placeNo.toString()},
            );
          },
        ),
      ),
    );
  }
}
