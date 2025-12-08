import '../../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/constants/data.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../core/ui/carousel_image_view.dart';
import '../../../places/models/places.dart';
import '../../../common/widgets/basic_request_card_widget.dart';
import 'sections/place_textual_info_section.dart';
import 'sections/map_view_section.dart';
import '../../../common/widgets/google_reviews_section.dart';
import '../../../common/widgets/horizontal_section_widget.dart';
import '../../../home/providers/famous_places_provider.dart';
import '../../../home/models/search_option_model.dart';
import '../../../../gen/assets.gen.dart';
import '../../../common/widgets/place/place_card.dart' as place_card;
import 'package:go_router/go_router.dart';
import '../details_screen.dart';
import 'basic_info_constants.dart';

class BasicInfoTab extends ConsumerWidget {
  const BasicInfoTab({required this.model, super.key});

  final FetchPlacesResponse model;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final imageUrls = model.imageUrls?.take(5).toList();
    final isLibrary = model.placeType == BasicInfoConstants.libraryPlaceType;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: isLibrary ? theme.spacing.large : theme.spacing.extraLarge * 2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (imageUrls != null && imageUrls.isNotEmpty)
                _buildImageCarousel(theme, imageUrls),
              _buildContentSection(context, ref, theme),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImageCarousel(AppTheme theme, List<String> imageUrls) {
    return Stack(
      children: [
        CarouselImageView(imageUrls: imageUrls, height: 240),
        Positioned(
          bottom: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: theme.color.textPrimary.withValues(
                alpha: BasicInfoConstants.overlayOpacity,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '구글 제공 이미지',
              style: theme.typo.body2.copyWith(
                color: theme.color.onPrimary,
                fontSize: BasicInfoConstants.overlayTextFontSize,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentSection(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
  ) {
    return Container(
      color: theme.color.onSurface,
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlaceTextualInfoSection(model: model),
            SizedBox(height: theme.spacing.large),
            _buildMapSection(),
            _buildReviewsSection(theme),
            SizedBox(height: theme.spacing.small),
            _buildReportCard(),
            SizedBox(height: theme.spacing.extraLarge),
            _buildRecentPlacesSection(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    return MapViewSection(
      latitude: model.latitude,
      longitude: model.longitude,
      currentPlaceType: model.placeType,
      currentPlaceName: model.placeName,
    );
  }

  Widget _buildReviewsSection(AppTheme theme) {
    if (model.reviews == null || model.reviews!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        SizedBox(height: theme.spacing.extraLarge),
        GoogleReviewsSection<GooglePlaceReviewItem>(
          reviews: AsyncData(model.reviews!),
          rating: model.rating,
          reviewCount: model.reviewCount,
        ),
      ],
    );
  }

  Widget _buildReportCard() {
    return AppCard(
      type: AppCardType.primary,
      child: BasicRequestCardWidget(
        imageAssetPath: Assets.images.states.placeNotFound.path,
        title: '문제가 있나요?',
        subtitle: '장소의 내용이 잘못되었나요?\n저희에게 알려주세요!',
        urlToGo:
            '${REPORT_WRONG_PLACE_INFORMATION_URL}?entry.1806459166=${model.placeNo.toString()}&entry.1290062398=${model.placeName}',
        buttonText: '바로 잡기',
      ),
    );
  }

  Widget _buildRecentPlacesSection(BuildContext context, WidgetRef ref) {
    return Consumer(
      builder: (context, ref, child) {
        final famousPlaces = ref.watch(famousPlacesProvider(SortBy.recently));

        return HorizontalSectionWidget<FetchPlacesResponse>(
          title: '최근 추가된 장소',
          items: famousPlaces,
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
      },
    );
  }
}
