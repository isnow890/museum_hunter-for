import '../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/base/app_card.dart';
import '../../../core/ui/buttons/view_more_button.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../home/screens/widgets/tourism_compact_card.dart';
import '../../tourism/models/tourism_nearby_view_data.dart';
import '../../tourism/screens/tourism_detail_screen.dart';
import 'async_value_widget.dart';

/// 관광 정보 섹션 위젯 (공통)
///
/// "내 주변 가볼만한 곳", "내 주변 레저", "내 주변 문화" 등의
/// 관광 정보를 표시하는 공통 섹션 위젯
class TourismSectionWidget extends StatelessWidget {
  const TourismSectionWidget({
    super.key,
    required this.title,
    required this.value,
    required this.onRetry,
    this.onViewMore,
    this.emptyMessage = '주변에서 추천할 만한 장소를 찾지 못했어요.',
  });

  final String title;
  final AsyncValue<List<TourismNearbyViewData>> value;
  final VoidCallback onRetry;
  final VoidCallback? onViewMore;
  final String emptyMessage;

  static const double _cardWidth = 160.0;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final theme = ref.watch(themeServiceProvider);

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme),
              SizedBox(height: theme.spacing.medium),
              _buildContent(context, theme),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(AppTheme theme) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        if (onViewMore != null) ViewMoreButton(onPressed: onViewMore!),
      ],
    );
  }

  Widget _buildContent(BuildContext context, AppTheme theme) {
    return AsyncValueWidget<List<TourismNearbyViewData>>(
      value: value,
      onRetry: onRetry,
      loading: _buildLoading(theme),
      dataBuilder: (items) => items.isEmpty
          ? _buildEmptyState(theme)
          : _buildTourismList(context, theme, items),
    );
  }

  Widget _buildLoading(AppTheme theme) {
    return SizedBox(
      height: 200,
      child: Center(
        child: AppLoadingIndicator(
          type: AppLoadingType.circular,
          color: theme.color.primary,
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppTheme theme) {
    return AppCard(
      type: AppCardType.secondary,
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.large),
        child: Row(
          children: [
            Icon(
              Icons.sentiment_dissatisfied_outlined,
              color: theme.color.textSecondary,
            ),
            SizedBox(width: theme.spacing.medium),
            Expanded(
              child: Text(
                emptyMessage,
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTourismList(
    BuildContext context,
    AppTheme theme,
    List<TourismNearbyViewData> items,
  ) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final double dynamicHeight = 200.0 + (textScale > 1.0 ? (textScale - 1.0) * 100 : 0);

    return SizedBox(
      height: dynamicHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => SizedBox(width: theme.spacing.medium),
        itemBuilder: (context, index) => _buildTourismCard(
          context,
          items[index],
          dynamicHeight,
        ),
      ),
    );
  }

  Widget _buildTourismCard(
    BuildContext context,
    TourismNearbyViewData item,
    double dynamicHeight,
  ) {
    return SizedBox(
      width: _cardWidth,
      child: TourismCompactCard(
        data: item,
        width: _cardWidth,
        height: dynamicHeight - 20,
        onTap: () {
          context.pushNamed(
            TourismDetailScreen.routeName,
            queryParameters: {
              'contentId': item.contentId,
              'contentTypeId': item.contentTypeId,
            },
          );
        },
      ),
    );
  }
}
