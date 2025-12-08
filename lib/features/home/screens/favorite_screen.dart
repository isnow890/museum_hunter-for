import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../common/widgets/async_value_widget.dart';
import '../../common/widgets/museum_finder_card.dart';
import '../../favorites/providers/favorite_notifier_provider.dart';
import '../../places/models/places.dart';
import '../widgets/favorite_list_skeleton.dart';

class FavoriteScreen extends ConsumerWidget {
  static String get routeName => 'favorite';

  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteListProvider);
    final theme = ref.watch(themeServiceProvider);

    return _buildScaffold(ref, favorites, theme);
  }

  Widget _buildScaffold(
    WidgetRef ref,
    AsyncValue<FavoriteListState> favorites,
    AppTheme theme,
  ) {
    return DefaultLayout.withTitle(
      title: '즐겨찾기',
      canBack: true,
      child: _buildContent(ref, favorites, theme),
    );
  }

  Widget _buildContent(
    WidgetRef ref,
    AsyncValue<FavoriteListState> favorites,
    AppTheme theme,
  ) {
    return AsyncValueWidget(
      value: favorites,
      onRetry: () {
        // 즐겨찾기 목록 ?�시 로드
        ref.invalidate(favoriteListProvider);
      },
      dataBuilder: (data) {
        final places = data.places;

        if (places.isEmpty) {
          return _buildNoFavoritePlace(theme);
        }
        return _buildFavoriteList(places);
      },
      error: const CustomErrorWidget(null, null),
      loading: const FavoriteListSkeleton(),
    );
  }

  Widget _buildFavoriteList(List<FetchPlacesResponse> places) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: places.length,
      itemBuilder: (BuildContext context, int index) {
        final selected = places[index];
        return _buildFavoriteItem(selected);
      },
    );
  }

  Widget _buildFavoriteItem(FetchPlacesResponse selected) {
    return MuseumFinderCard(
      placeName: selected.placeName,
      shortAddress: selected.shortAddress,
      distance: selected.distance.toString(),
      placeType: selected.placeType,
      isForFree: selected.isForFree,
      placeNo: selected.placeNo,
      imageUrl: selected.imageUrl!,
      isFavorite: selected.isFavorite,
      aiAnalysis: selected.aiAnalysis,
      recommendationScores: selected.recommendationScores,
    );
  }

  Widget _buildNoFavoritePlace(AppTheme theme) {
    return Column(
      children: [
        SizedBox(height: theme.spacing.large),
        Center(
          child: Text(
            '즐겨찾는 장소가 없습니다.',
            style: theme.typo.body1.copyWith(color: theme.color.disabledText),
          ),
        ),
      ],
    );
  }
}
