import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/analytics/analytics_provider.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/buttons/view_more_button.dart';
import '../../../../core/ui/common_carousel_view.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../../core/ui/states/empty_state_widget.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../auth/providers/global_notifier_provider.dart';
import '../../../common/widgets/horizontal_section_widget.dart';
import '../../../common/widgets/place/place_card.dart';
import '../../../details/screens/details_screen.dart';
import '../../../favorites/providers/favorite_notifier_provider.dart';
import '../../../favorites/screens/favorites_list_screen.dart';
import '../../../library/providers/library_provider.dart';
import '../../../library/screens/library_detail_screen.dart';
import '../../../library/widgets/library_card.dart';
import '../../../map/providers/library_markers_provider.dart';
import '../../../places/models/places.dart';
import '../../../tourism/models/tourism_nearby_view_data.dart';
import '../../../tourism/providers/nearby_attraction_provider.dart';
import '../../../tourism/providers/nearby_festival_provider.dart';
import '../../../tourism/screens/tourism_detail_screen.dart';
import '../../../tourism/screens/tourism_list_screen.dart';
import '../../../visited/data/models/visited_models.dart';
import '../../../visited/providers/visited_places_provider.dart';
import '../../../visited/screens/visited_places_screen.dart';
import '../../providers/child_library_provider.dart';
import 'tourism_compact_card.dart';

/// 주간 어린이 도서관 섹션
class ChildLibrarySection extends ConsumerWidget {
  const ChildLibrarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libraries = ref.watch(childLibraryProvider);
    final theme = ref.watch(themeServiceProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: _buildSection(context, ref, libraries),
    );
  }

  Widget _buildSection(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<FetchPlacesResponse>> libraries,
  ) {
    return HorizontalSectionWidget<FetchPlacesResponse>(
      title: '주변 도서관',
      items: libraries,
      maxItems: 6,
      onViewMorePressed: null,
      emptyBuilder: (appTheme) => const SizedBox(
        width: double.infinity,
        child: EmptyStateWidget(
          message: '주간 도서관을 찾지 못했어요',
          description: '위치 권한을 허용하거나 다른 지역을 선택해보세요',
        ),
      ),
      itemBuilder: (place, index) => _buildLibraryCard(context, ref, place),
    );
  }

  Widget _buildLibraryCard(
    BuildContext context,
    WidgetRef ref,
    FetchPlacesResponse place,
  ) {
    return LibraryCard(
      libraryName: place.placeName,
      shortAddress: place.shortAddress,
      placeNo: place.placeNo,
      distanceKm: place.distance,
      onTap: () => _handleLibraryTap(context, ref, place),
    );
  }

  void _handleLibraryTap(
    BuildContext context,
    WidgetRef ref,
    FetchPlacesResponse place,
  ) {
    if (place.placeType == 7) {
      final librariesAsync = ref.read(librariesProvider);
      final libraries = librariesAsync.valueOrNull;
      if (libraries != null) {
        final targetServerId = place.placeNo.isNegative
            ? -place.placeNo
            : place.placeNo;
        final library = libraries.firstWhereOrNull(
          (item) => item.serverId == targetServerId,
        );
        if (library != null) {
          final markerData = LibraryMarkerData(library: library);
          context.pushNamed(
            LibraryDetailScreen.routeName,
            extra: markerData.toLibraryBookInfoModel(
              distanceKm: place.distance,
            ),
          );
          return;
        }
      }
      debugPrint('[MainDashboard] 도서관 세부 정보를 찾지 못했어요 ${place.placeName}');
      return;
    }

    ref
        .read(analyticsServiceProvider)
        .childLibraryCardTap(placeNo: place.placeNo);
    context.pushNamed(
      DetailsScreen.routeName,
      pathParameters: {'placeNo': place.placeNo.toString()},
    );
  }
}

/// 주간 축제/행사 섹션
class NearbyFestivalsSection extends ConsumerWidget {
  const NearbyFestivalsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final festivals = ref.watch(nearbyFestivalProvider);
    final theme = ref.watch(themeServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '이번 주 축제/행사',
                style: theme.typo.headline6.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.color.textPrimary,
                ),
              ),
              if (_hasFestivalItems(festivals))
                ViewMoreButton(
                  onPressed: () {
                    context.pushNamed(
                      TourismListScreen.routeName,
                      queryParameters: {
                        'type': TourismListType.festival.queryValue,
                      },
                    );
                  },
                ),
            ],
          ),
        ),
        SizedBox(height: theme.spacing.medium),
        _buildFestivalContent(context, theme, festivals),
      ],
    );
  }

  bool _hasFestivalItems(AsyncValue<List<TourismNearbyViewData>> festivals) {
    return festivals.when(
      data: (items) => items.isNotEmpty,
      loading: () => false,
      error: (_, __) => false,
    );
  }

  Widget _buildFestivalContent(
    BuildContext context,
    AppTheme theme,
    AsyncValue<List<TourismNearbyViewData>> festivals,
  ) {
    return festivals.when(
      data: (data) {
        if (data.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
            child: const EmptyStateWidget(
              message: '주간 축제 정보를 찾지 못했어요',
              description: '다른 지역을 선택해보세요',
            ),
          );
        }

        final displayItems = data.take(6).toList();
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
          child: CommonCarouselView(
            items: displayItems,
            height: 200,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 5),
            showIndicator: true,
            borderRadius: BorderRadius.circular(theme.shape.radiusLg),
            viewportFraction: 1,
            itemBuilder: (item, index) {
              final festivalItem = item as TourismNearbyViewData;
              return TourismCompactCard(
                data: festivalItem,
                width: double.infinity,
                height: 200,
                onTap: () {
                  context.pushNamed(
                    TourismDetailScreen.routeName,
                    queryParameters: {
                      'contentId': festivalItem.contentId,
                      'contentTypeId': festivalItem.contentTypeId,
                    },
                  );
                },
              );
            },
          ),
        );
      },
      loading: () => Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
        child: AppSkeletonizer(
          enabled: true,
          child: SizedBox(
            height: 200,
            child: Row(
              children: [
                Expanded(child: _buildFestivalSkeletonCard(theme)),
                SizedBox(width: theme.spacing.small),
                Expanded(child: _buildFestivalSkeletonCard(theme)),
              ],
            ),
          ),
        ),
      ),
      error: (_, __) => Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
        child: const EmptyStateWidget(
          message: '축제/행사 정보를 불러오지 못했습니다',
          description: '잠시 후 다시 시도해주세요',
        ),
      ),
    );
  }

  Widget _buildFestivalSkeletonCard(AppTheme theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.color.hintBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsets.all(theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Icon(
              Icons.image,
              size: 48,
              color: theme.color.hintBackground,
            ),
          ),
          Text(
            '축제 이름',
            style: theme.typo.subtitle1.copyWith(
              color: theme.color.hintBackground,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: theme.spacing.xSmall),
          Text(
            '주소 정보',
            style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
          ),
        ],
      ),
    );
  }
}

/// 주간 가볼만한 곳 섹션
class NearbyAttractionsSection extends ConsumerWidget {
  const NearbyAttractionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attractions = ref.watch(nearbyAttractionProvider);
    final theme = ref.watch(themeServiceProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: HorizontalSectionWidget<TourismNearbyViewData>(
        title: '가볼만한 곳',
        items: attractions,
        maxItems: 6,
        onViewMorePressed: () {
          context.pushNamed(
            TourismListScreen.routeName,
            queryParameters: {'type': TourismListType.attraction.queryValue},
          );
        },
        emptyBuilder: (appTheme) => const SizedBox(
          width: double.infinity,
          child: EmptyStateWidget(
            message: '주변에서 추천할 만한 곳을 찾지 못했어요',
            description: '다른 지역을 선택해보세요',
          ),
        ),
        itemBuilder: (item, index) {
          return PlaceCard(
            museumName: item.title,
            imageUrl: item.thumbnailUrl ?? '',
            shortAddress: item.address,
            placeholderAsset: Assets.images.placeHolders.placePlaceHolder.path,
            distanceKm: item.distanceKm,
            onTap: () {
              context.pushNamed(
                TourismDetailScreen.routeName,
                queryParameters: {
                  'contentId': item.contentId,
                  'contentTypeId': item.contentTypeId,
                },
              );
            },
          );
        },
      ),
    );
  }
}

/// 방문한 장소 섹션
class VisitedPlacesSection extends ConsumerWidget {
  const VisitedPlacesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final globalUser = ref.watch(globalNotifierProvider);
    final theme = ref.watch(themeServiceProvider);

    if (globalUser == null) {
      return const SizedBox.shrink();
    }

    final visitedPlacesAsync = ref.watch(visitedPlacesProvider);

    return visitedPlacesAsync.when(
      data: (visitedGroups) {
        final visitedPlaces = <VisitedPlaceDetail>[];
        for (final group in visitedGroups) {
          visitedPlaces.addAll(group.places);
        }

        if (visitedPlaces.isEmpty) {
          return const SizedBox.shrink();
        }

        final items = AsyncValue.data(visitedPlaces);

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
          child: HorizontalSectionWidget<VisitedPlaceDetail>(
            title: '최근 가본 곳 다시 보기',
            items: items,
            onViewMorePressed: () {
              context.pushNamed(VisitedPlacesScreen.routeName);
            },
            itemBuilder: (place, index) => PlaceCard(
              placeNo: place.placeNo,
              museumName: place.placeName,
              imageUrl: place.imageUrl ?? '',
              shortAddress: place.shortAddress,
              placeholderAsset:
                  Assets.images.placeHolders.placePlaceHolder.path,
              onTap: () => GoRouter.of(context).pushNamed(
                DetailsScreen.routeName,
                pathParameters: {'placeNo': place.placeNo.toString()},
              ),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

/// 즐겨찾기 섹션
class FavoritePlacesSection extends ConsumerWidget {
  const FavoritePlacesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final globalUser = ref.watch(globalNotifierProvider);
    final theme = ref.watch(themeServiceProvider);

    if (globalUser == null) {
      return const SizedBox.shrink();
    }

    final favoritesAsync = ref.watch(favoriteListProvider);

    return favoritesAsync.when(
      data: (favoriteState) {
        final places = favoriteState.places;
        if (places.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
          child: HorizontalSectionWidget<FetchPlacesResponse>(
            title: '나의 즐겨찾기',
            items: AsyncValue.data(places),
            onViewMorePressed: () {
              context.pushNamed(FavoritesListScreen.routeName);
            },
            itemBuilder: (place, index) => PlaceCard(
              placeNo: place.placeNo,
              museumName: place.placeName,
              imageUrl: place.imageUrl ?? '',
              shortAddress: place.shortAddress,
              placeholderAsset:
                  Assets.images.placeHolders.placePlaceHolder.path,
              onTap: () => GoRouter.of(context).pushNamed(
                DetailsScreen.routeName,
                pathParameters: {'placeNo': place.placeNo.toString()},
              ),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
