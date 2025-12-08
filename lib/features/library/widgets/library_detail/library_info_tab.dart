import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/constants/data.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../../gen/assets.gen.dart';
import '../../../common/widgets/basic_request_card_widget.dart';
import '../../../common/widgets/horizontal_section_widget.dart';
import '../../../details/screens/details_screen.dart';
import '../../../details/screens/widgets/sections/map_view_section.dart';
import '../../../home/models/search_option_model.dart';
import '../../../home/providers/famous_places_provider.dart';
import '../../../common/widgets/place/place_card.dart' as place_card;
import '../../../places/models/places.dart';
import '../../data/models/library_book_info_model.dart';
import 'library_textual_info_section.dart';

/// 도서관 정보 탭
class LibraryInfoTab extends ConsumerWidget {
  final LibraryBookInfoModel library;

  const LibraryInfoTab({super.key, required this.library});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: theme.spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 도서관 기본 정보 (항상 표시)
          Padding(
            padding: EdgeInsets.all(theme.spacing.large),
            child: Column(
              children: [
                LibraryTextualInfoSection(library: library),
                SizedBox(height: theme.spacing.medium),
                _buildLibraryLocationMap(context, ref),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLibraryLocationMap(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Column(
      children: [
        _buildMapSection(theme),
        SizedBox(height: theme.spacing.small),
        _buildReportCard(theme),
        SizedBox(height: theme.spacing.extraLarge),
        _buildRecentPlacesSection(context, ref, theme),
      ],
    );
  }

  Widget _buildMapSection(AppTheme theme) {
    return MapViewSection(
      latitude: library.latitude ?? 0.0,
      longitude: library.longitude ?? 0.0,
      currentPlaceType: 7,
      currentPlaceName: library.name,
    );
  }

  Widget _buildReportCard(AppTheme theme) {
    return AppCard(
      type: AppCardType.primary,
      child: BasicRequestCardWidget(
        imageAssetPath: Assets.images.states.placeNotFound.path,
        title: '문제가 있나요?',
        subtitle: '도서관의 내용이 잘못되었나요?\n저희에게 알려주세요!',
        urlToGo:
            '${REPORT_WRONG_PLACE_INFORMATION_URL}?entry.1806459166=${library.code}&entry.1290062398=${library.name}',
        buttonText: '바로 잡기',
      ),
    );
  }

  Widget _buildRecentPlacesSection(BuildContext context, WidgetRef ref, AppTheme theme) {
    final famousPlaces = ref.watch(famousPlacesProvider(SortBy.recently));

    return famousPlaces.when(
      loading: () => Padding(
        padding: EdgeInsets.all(theme.spacing.large),
        child: _buildPlacesSkeleton(theme),
      ),
      error: (error, stack) => _buildPlacesErrorState(theme),
      data: (places) => _buildPlacesList(context, places),
    );
  }

  Widget _buildPlacesErrorState(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.all(theme.spacing.large),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: theme.color.textSecondary,
            ),
            SizedBox(height: theme.spacing.medium),
            Text(
              '최근 추가된 장소를 불러올 수 없습니다',
              style: theme.typo.body1.copyWith(color: theme.color.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlacesList(BuildContext context, List<FetchPlacesResponse> places) {
    return HorizontalSectionWidget<FetchPlacesResponse>(
      title: '최근 추가된 장소',
      items: AsyncValue.data(places),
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
    );
  }

  Widget _buildPlacesSkeleton(AppTheme theme) {
    return AppSkeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 섹션 헤더 스켈레톤
          Container(
            width: 150,
            height: 24,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          SizedBox(height: theme.spacing.medium),
          // 장소 카드 스켈레톤 그리드
          GridView.builder(
            shrinkWrap: true,
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: theme.spacing.medium,
              mainAxisSpacing: theme.spacing.medium,
            ),
            itemCount: 4, // 4개 장소 스켈레톤
            itemBuilder: (context, index) => _buildPlaceCardSkeleton(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceCardSkeleton(AppTheme theme) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: theme.color.surface,
        border: Border.all(
          color: theme.color.borderColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 이미지 스켈레톤
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  Icons.place,
                  size: 40,
                  color: theme.color.hintBackground,
                ),
              ),
            ),
          ),
          SizedBox(height: theme.spacing.small),
          // 텍스트 정보 스켈레톤
          Expanded(
            flex: 3,
            child: Padding(
              padding: EdgeInsets.all(theme.spacing.small),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '장소 이름이 표시됩니다',
                    style: theme.typo.subtitle2.copyWith(
                      color: theme.color.hintBackground,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: theme.spacing.xSmall),
                  Text(
                    '주소 정보가 표시됩니다',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.hintBackground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
