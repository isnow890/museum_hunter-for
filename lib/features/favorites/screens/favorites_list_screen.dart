import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../core/ui/states/empty_state_widget.dart';
import '../../common/widgets/async_value_widget.dart';
import '../providers/favorite_notifier_provider.dart';
import '../../details/screens/details_screen.dart';
import '../../common/widgets/place/place_card.dart';
import '../../../core/ui/layouts/default_layout.dart';

class FavoritesListScreen extends ConsumerWidget {
  const FavoritesListScreen({super.key});

  static const routeName = 'favorites-list';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final favoritesList = ref.watch(favoriteListProvider);

    return DefaultLayout.withTitle(
      title: '즐겨찾기',
      canBack: true,
      child: AsyncValueWidget(
        value: favoritesList,
        dataBuilder: (favoriteState) {
          final places = favoriteState.places;

          if (places.isEmpty) {
            return const EmptyStateWidget(
              message: '즐겨찾기한 장소가 없어요',
              description: '관심있는 장소를 즐겨찾기에 추가해보세요',
              icon: Icons.favorite_border,
            );
          }

          return Padding(
            padding: EdgeInsets.all(theme.spacing.medium),
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.89, // 160/180 = 0.89 (PlaceCard 비율에 맞춤)
                crossAxisSpacing: theme.spacing.small,
                mainAxisSpacing: theme.spacing.small,
              ),
              itemCount: places.length,
              itemBuilder: (context, index) {
                final place = places[index];
                return PlaceCard(
                  placeNo: place.placeNo,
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
          );
        },
        loading: Center(
          child: AppLoadingIndicator(
            type: AppLoadingType.circular,
            color: theme.color.primary,
          ),
        ),
        onRetry: () => ref.invalidate(favoriteListProvider),
      ),
    );
  }
}
