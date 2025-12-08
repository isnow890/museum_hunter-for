import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../core/ui/states/empty_state_widget.dart';
import '../../common/widgets/async_value_widget.dart';
import '../models/enums.dart';
import '../models/tourism_nearby_view_data.dart';
import '../providers/nearby_attraction_provider.dart';
import '../providers/nearby_category_provider.dart';
import '../providers/nearby_festival_provider.dart';
import '../providers/nearby_tourism_by_location_provider.dart';
import 'tourism_detail_screen.dart';
import '../../home/screens/widgets/tourism_compact_card.dart';

enum TourismListType {
  festival,
  attraction,
  culture,
  leisure,
  restaurant,
  course,
}

extension TourismListTypeX on TourismListType {
  String get queryValue => name;

  String getTitle({String? baseLocationName}) {
    final prefix = baseLocationName ?? '내';
    return switch (this) {
      TourismListType.festival => '$prefix 주변 축제/행사',
      TourismListType.attraction => '$prefix 주변 가볼만한 곳',
      TourismListType.culture => '$prefix 주변 문화/예술 공간',
      TourismListType.leisure => '$prefix 주변 레저 & 액티비티',
      TourismListType.restaurant => '$prefix 주변 맛집 탐험',
      TourismListType.course => '추천 여행 코스',
    };
  }

  String get title => getTitle();

  bool get isFestival => this == TourismListType.festival;

  TourMainCategory? get mainCategory => switch (this) {
    TourismListType.festival => TourMainCategory.festival,
    TourismListType.attraction => TourMainCategory.attraction,
    TourismListType.culture => TourMainCategory.culture,
    TourismListType.leisure => TourMainCategory.leisure,
    TourismListType.restaurant => TourMainCategory.restaurant,
    TourismListType.course => TourMainCategory.course,
  };
}

TourismListType tourismListTypeFromQuery(String? value) {
  return TourismListType.values.firstWhere(
    (type) => type.name == value,
    orElse: () => TourismListType.festival,
  );
}

TourismListType tourismListTypeFromMainCategory(TourMainCategory category) {
  return TourismListType.values.firstWhere(
    (type) => type.mainCategory == category,
    orElse: () => TourismListType.attraction,
  );
}

class TourismListScreen extends ConsumerWidget {
  const TourismListScreen({
    required this.type,
    this.latitude,
    this.longitude,
    this.baseLocationName,
    super.key,
  });

  static const routeName = 'tourism-list';

  final TourismListType type;
  final double? latitude;
  final double? longitude;
  final String? baseLocationName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final hasCustomLocation = latitude != null && longitude != null;
    final data = _watchData(ref, hasCustomLocation);

    return DefaultLayout.withTitle(
      title: type.getTitle(baseLocationName: baseLocationName),
      canBack: true,
      layout: LayoutConfig(backgroundColor: theme.color.surface),
      child: AsyncValueWidget<List<TourismNearbyViewData>>(
        value: data,
        onRetry: () => _handleRetry(ref, hasCustomLocation),
        loading: _buildLoadingSkeleton(theme),
        dataBuilder: (items) => _buildDataContent(context, theme, items),
      ),
    );
  }

  AsyncValue<List<TourismNearbyViewData>> _watchData(
    WidgetRef ref,
    bool hasCustomLocation,
  ) {
    if (hasCustomLocation) {
      return ref.watch(
        nearbyTourismByLocationProvider(
          latitude: latitude!,
          longitude: longitude!,
          category: type.mainCategory ?? TourMainCategory.attraction,
        ),
      );
    }
    return switch (type) {
      TourismListType.festival => ref.watch(nearbyFestivalProvider),
      TourismListType.attraction => ref.watch(nearbyAttractionProvider),
      _ => ref.watch(
        nearbyTourismCategoryProvider(
          type.mainCategory ?? TourMainCategory.attraction,
        ),
      ),
    };
  }

  void _handleRetry(WidgetRef ref, bool hasCustomLocation) {
    if (hasCustomLocation) {
      ref.invalidate(
        nearbyTourismByLocationProvider(
          latitude: latitude!,
          longitude: longitude!,
          category: type.mainCategory ?? TourMainCategory.attraction,
        ),
      );
      return;
    }

    switch (type) {
      case TourismListType.festival:
        ref.invalidate(nearbyFestivalProvider);
        break;
      case TourismListType.attraction:
        ref.invalidate(nearbyAttractionProvider);
        break;
      default:
        final category = type.mainCategory ?? TourMainCategory.attraction;
        ref.invalidate(nearbyTourismCategoryProvider(category));
    }
  }

  Widget _buildLoadingSkeleton(AppTheme theme) {
    return AppSkeletonizer(
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSourceText(theme),
            SizedBox(height: theme.spacing.small),
            Expanded(
              child: ListView.separated(
                itemCount: 5,
                separatorBuilder: (_, __) =>
                    SizedBox(height: theme.spacing.medium),
                itemBuilder: (_, __) => _buildSkeletonItem(theme),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonItem(AppTheme theme) {
    return Container(
      width: double.infinity,
      height: 180,
      padding: EdgeInsets.all(theme.spacing.medium),
      decoration: BoxDecoration(
        color: theme.color.hintBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '관광지 이름이 여기에 표시됩니다',
            style: theme.typo.subtitle1.copyWith(
              color: theme.color.hintBackground,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            '서울시 종로구 주소',
            style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
            maxLines: 1,
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            '로딩 중입니다',
            style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
            maxLines: 1,
          ),
          const Spacer(),
          Row(
            children: [
              Text(
                '카테고리',
                style: theme.typo.body2.copyWith(
                  color: theme.color.hintBackground,
                ),
              ),
              const Spacer(),
              Text(
                '1.5km',
                style: theme.typo.body2.copyWith(
                  color: theme.color.hintBackground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDataContent(
    BuildContext context,
    AppTheme theme,
    List<TourismNearbyViewData> items,
  ) {
    if (items.isEmpty) {
      return _buildEmptyState(theme);
    }

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final double dynamicHeight =
        180.0 + (textScale > 1.0 ? (textScale - 1.0) * 80 : 0);

    return Padding(
      padding: EdgeInsets.all(theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSourceText(theme),
          SizedBox(height: theme.spacing.small),
          Expanded(
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) =>
                  SizedBox(height: theme.spacing.medium),
              itemBuilder: (ctx, index) {
                final item = items[index];
                return TourismCompactCard(
                  data: item,
                  width: double.infinity,
                  height: dynamicHeight,
                  onTap: () {
                    ctx.pushNamed(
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
          ),
        ],
      ),
    );
  }

  Widget _buildSourceText(AppTheme theme) {
    return Row(
      children: [
        const Spacer(),
        Text(
          '자료 제공: 한국관광공사',
          style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
        ),
      ],
    );
  }

  Widget _buildEmptyState(AppTheme theme) {
    final message = switch (type) {
      TourismListType.festival => '30일 이내 진행 중인 행사가 없어요',
      TourismListType.attraction => '주변에서 추천할 만한 장소를 찾지 못했어요',
      TourismListType.culture => '근처 문화/예술 공간을 찾지 못했어요',
      TourismListType.leisure => '함께 즐길 수 있는 레저/액티비티가 없어요',
      TourismListType.restaurant => '맛집 정보를 불러오지 못했어요',
      TourismListType.course => '추천 여행 코스를 찾지 못했어요',
    };
    final description = switch (type) {
      TourismListType.festival => '다른 기간이나 지역을 선택해 보세요.',
      TourismListType.attraction ||
      TourismListType.culture ||
      TourismListType.leisure ||
      TourismListType.restaurant ||
      TourismListType.course => '다른 지역을 선택해 보세요.',
    };
    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.large),
        child: EmptyStateWidget(message: message, description: description),
      ),
    );
  }
}
