import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../../../core/ui/buttons/view_more_button.dart';
import '../../../../../core/ui/common_carousel_view.dart';
import '../../../../../core/ui/states/empty_state_widget.dart';
import '../../../../../features/common/widgets/async_value_widget.dart';
import '../../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../../../features/tourism/models/tourism_nearby_view_data.dart';
import '../../../../../features/tourism/screens/tourism_detail_screen.dart';
import '../../../../home/screens/widgets/tourism_compact_card.dart';
import 'category_models.dart';

class CategorySection extends ConsumerWidget {
  const CategorySection({
    super.key,
    required this.theme,
    required this.sectionState,
    this.onViewMore,
  });

  final AppTheme theme;
  final CategorySectionState sectionState;
  final VoidCallback? onViewMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        _buildContent(context, ref),
      ],
    );
  }

  Widget _buildHeader() {
    final config = sectionState.config;
    final value = sectionState.value;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  config.title,
                  style: theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              if (onViewMore != null && (value.asData?.value.isNotEmpty ?? false))
                ViewMoreButton(onPressed: onViewMore!),
            ],
          ),
          SizedBox(height: theme.spacing.medium),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref) {
    final config = sectionState.config;
    final asyncWidget = _buildAsyncWidget(context, ref);

    if (config.noPadding) {
      return asyncWidget;
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: asyncWidget,
    );
  }

  Widget _buildAsyncWidget(BuildContext context, WidgetRef ref) {
    return AsyncValueWidget<List<TourismNearbyViewData>>(
      value: sectionState.value,
      onRetry: () => ref.invalidate(sectionState.provider),
      loading: _buildLoadingSkeleton(),
      dataBuilder: (items) => _buildDataContent(context, items),
    );
  }

  Widget _buildLoadingSkeleton() {
    return SizedBox(
      height: 200,
      child: AppSkeletonizer(
        enabled: true,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          separatorBuilder: (_, __) => SizedBox(width: theme.spacing.medium),
          itemBuilder: (_, __) => SizedBox(
            width: 160,
            child: _SkeletonCard(theme: theme),
          ),
        ),
      ),
    );
  }

  Widget _buildDataContent(
    BuildContext context,
    List<TourismNearbyViewData> items,
  ) {
    final config = sectionState.config;

    if (items.isEmpty) {
      return EmptyStateWidget(
        message: config.emptyMessage,
        description: '위치 권한을 허용하거나 다른 지역을 선택해 보세요.',
      );
    }

    if (config.useCarousel) {
      const cardHeight = 200.0;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: CommonCarouselView(
          items: items,
          height: cardHeight,
          autoPlay: true,
          autoPlayInterval: const Duration(seconds: 4),
          showIndicator: true,
          borderRadius: theme.shape.lg,
          itemBuilder: (item, index) {
            final data = item as TourismNearbyViewData;
            return TourismCompactCard(
              data: data,
              width: double.infinity,
              height: cardHeight,
              onTap: () => _openDetail(context, data),
            );
          },
        ),
      );
    }

    const cardWidth = 160.0;
    const cardHeight = 180.0;

    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => SizedBox(width: theme.spacing.medium),
        itemBuilder: (context, index) {
          final item = items[index];
          return SizedBox(
            width: cardWidth,
            child: TourismCompactCard(
              data: item,
              width: cardWidth,
              height: cardHeight,
              onTap: () => _openDetail(context, item),
            ),
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, TourismNearbyViewData item) {
    context.pushNamed(
      TourismDetailScreen.routeName,
      queryParameters: {
        'contentId': item.contentId,
        'contentTypeId': item.contentTypeId,
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.theme});
  final AppTheme theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: theme.shape.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(theme.shape.lg.topLeft.x),
              ),
            ),
            child: Center(
              child: Icon(
                Icons.place,
                size: 40,
                color: theme.color.hintBackground,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(theme.spacing.small),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '장소 이름이 표시됩니다',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.hintBackground,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: theme.spacing.xSmall),
                Text(
                  '주소 정보',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.hintBackground,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
