import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/common/empty_state_card.dart';
import '../../common/widgets/async_value_widget.dart';
import '../providers/visited_places_provider.dart';
import '../data/models/visited_models.dart';
import '../../details/screens/details_screen.dart';
import '../../common/widgets/place/place_card.dart';

class VisitedPlacesScreen extends ConsumerWidget {
  const VisitedPlacesScreen({super.key});

  static const routeName = 'visited-places';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final visitedPlacesAsync = ref.watch(visitedPlacesProvider);

    return DefaultLayout.withTitle(
      title: '가본 장소',
      canBack: true,
      layout: LayoutConfig(backgroundColor: theme.color.onSurface),
      child: AsyncValueWidget<List<VisitedGroupByDate>>(
        value: visitedPlacesAsync,
        dataBuilder: (visitedGroups) {
          if (visitedGroups.isEmpty) {
            return EmptyStateCards.visited();
          }

          return ListView.separated(
            padding: EdgeInsets.all(theme.spacing.medium),
            itemCount: visitedGroups.length,
            separatorBuilder: (context, index) =>
                SizedBox(height: theme.spacing.extraLarge),
            itemBuilder: (context, index) {
              final group = visitedGroups[index];
              return _buildDateGroup(context, ref, group, theme);
            },
          );
        },
        loading: Center(
          child: AppLoadingIndicator(
            type: AppLoadingType.circular,
            color: theme.color.primary,
          ),
        ),
        onRetry: () => ref.invalidate(visitedPlacesProvider),
      ),
    );
  }

  /// 날짜별 그룹 위젯
  Widget _buildDateGroup(
    BuildContext context,
    WidgetRef ref,
    VisitedGroupByDate group,
    AppTheme theme,
  ) {
    final dateFormat = DateFormat('yyyy년 M월 d일 (E)', 'ko_KR');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 날짜 헤더
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.medium,
            vertical: theme.spacing.small,
          ),

          child: Text(
            dateFormat.format(group.createdAt),
            style: theme.typo.subtitle1.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
        ),
        SizedBox(height: theme.spacing.medium),

        // 해당 날짜의 장소들을 2열 그리드로 표시
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.89, // 160/180 = 0.89 (PlaceCard 비율에 맞춤)
            crossAxisSpacing: theme.spacing.medium,
            mainAxisSpacing: theme.spacing.small,
          ),
          itemCount: group.places.length,
          itemBuilder: (context, index) {
            final place = group.places[index];
            return PlaceCard(
              museumName: place.placeName,
              imageUrl: place.imageUrl ?? '',
              shortAddress: place.shortAddress,
              onTap: () => context.pushNamed(
                DetailsScreen.routeName,
                pathParameters: {'placeNo': place.placeNo.toString()},
              ),
            );
          },
        ),
      ],
    );
  }
}
