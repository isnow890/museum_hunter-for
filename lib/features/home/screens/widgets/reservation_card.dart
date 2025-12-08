import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../gen/assets.gen.dart';
import '../../../mypage/screens/child_profile_input_screen.dart';
import '../../../places/models/places.dart';
// import '../../../places/ui/components/free_or_not_pill.dart';
import '../../../details/screens/details_screen.dart';
import '../../../auth/providers/auth_notifier_provider.dart';
import '../../../common/widgets/login_prompt_widget.dart';
import '../../../places/ui/components/place_type_icon_text.dart';
import '../../../places/ui/components/image_with_overlay_pill.dart';
import '../../../mypage/providers/child_profile_provider.dart';
import '../../../curation/services/recommendation_calculation_service.dart';
import '../../widgets/child_recommendation_overlay.dart';
import '../../../favorites/providers/favorite_notifier_provider.dart';
import '../../../visited/providers/visited_notifier_provider.dart';

class ReservationCard extends ConsumerWidget {
  const ReservationCard({required this.model, super.key});

  final FetchPlacesResponse model;

  static const double _imageWidth = 100;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('model.updatedAt : ${model.updatedAt}');
    final theme = ref.watch(themeServiceProvider);
    final isVisited = ref.watch(
      visitedStateProvider.select(
        (state) => state[model.placeNo] ?? model.isVisited,
      ),
    );
    final isFavorite = ref.watch(
      favoriteFlagsProvider.select(
        (state) => state[model.placeNo] ?? model.isFavorite,
      ),
    );

    return GestureDetector(
      onTap: () => _navigateToDetails(context),
      child: AppCard(
        type: AppCardType.primary,
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.medium,
          vertical: theme.spacing.extraSmall,
        ),
        child: _buildCardContent(context, ref, theme, isVisited, isFavorite),
      ),
    );
  }

  void _navigateToDetails(BuildContext context) {
    context.pushNamed(
      DetailsScreen.routeName,
      pathParameters: {'placeNo': model.placeNo.toString()},
    );
  }

  Widget _buildCardContent(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
    bool isVisited,
    bool isFavorite,
  ) {
    return Stack(
      children: [
        _buildMainColumn(context, ref, theme),
        _buildStatusIconsOverlay(theme, isVisited, isFavorite),
      ],
    );
  }

  Widget _buildMainColumn(BuildContext context, WidgetRef ref, AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 2),
        _buildContentStack(context, ref, theme),
        SizedBox(height: theme.spacing.medium),
      ],
    );
  }

  Widget _buildContentStack(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
  ) {
    return Stack(
      children: [
        // 최소 높이 보장 (이미지 너비와 1:1 비율 정도)
        const SizedBox(height: _imageWidth),
        // 텍스트 섹션 (높이 결정)
        Padding(
          padding: EdgeInsets.only(left: _imageWidth + theme.spacing.medium),
          child: _buildTextSection(context, ref, theme),
        ),
        // 이미지 섹션 (높이에 맞춰 늘어남)
        Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: _imageWidth,
          child: _buildImageSection(context, theme),
        ),
      ],
    );
  }

  Widget _buildTextSection(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        _buildPlaceTypeRow(theme),
        const SizedBox(height: 2),
        _buildOneWordText(theme),
        _buildPlaceName(context, theme),
        SizedBox(height: theme.spacing.extraSmall),
        _buildPlaceAddress(context, theme),
        SizedBox(height: theme.spacing.small),
        _buildCompactChildrenSection(context, ref, theme),
      ],
    );
  }

  Widget _buildImageSection(BuildContext context, AppTheme theme) {
    return ImageWithOverlayPill(
      imageUrl: model.imageUrl ?? '',
      width: _imageWidth,
      customOverlayWidget: _buildOverlayPills(theme),
      onTap: () => _navigateToDetails(context),
    );
  }

  Widget _buildPlaceTypeRow(AppTheme theme) {
    return PlaceTypeIconText(
      placeType: model.placeType,
      iconSize: 16,
      gap: theme.spacing.extraSmall,
      textStyle: theme.typo.body2.copyWith(
        color: theme.color.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildOneWordText(AppTheme theme) {
    if (model.aiAnalysis?.oneWord == null ||
        model.aiAnalysis!.oneWord!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          model.aiAnalysis!.oneWord!,
          style: theme.typo.body2.copyWith(
            color: theme.color.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: theme.spacing.extraSmall),
      ],
    );
  }

  Widget _buildStatusIconsOverlay(
    AppTheme theme,
    bool isVisited,
    bool isFavorite,
  ) {
    return Positioned(
      top: 6,
      right: 4,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _buildStatusIcons(theme, isVisited, isFavorite),
      ),
    );
  }

  /// 이미지 오버레이 pill 위젯 (예약필요만 표시)
  Widget? _buildOverlayPills(AppTheme theme) {
    if (!model.isReservationRequired) {
      return null;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.color.textPrimary.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '예약필요',
        style: theme.typo.body2.copyWith(
          color: theme.color.onPrimary,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// 상태 아이콘들 (가본곳, 즐겨찾기)
  List<Widget> _buildStatusIcons(
    AppTheme theme,
    bool isVisited,
    bool isFavorite,
  ) {
    final icons = <Widget>[];

    // 가본곳 아이콘
    if (isVisited) {
      icons.add(
        Image.asset(
          Assets.images.places.mini.visitedMini.path,
          width: 16,
          height: 16,
        ),
      );
    }

    // 즐겨찾기 아이콘
    if (isFavorite) {
      if (icons.isNotEmpty) {
        icons.add(const SizedBox(width: 4));
      }
      icons.add(
        SvgPicture.asset(
          Assets.icons.features.bookmarkFilled.path,
          width: 16,
          height: 16,
          colorFilter: ColorFilter.mode(theme.color.star, BlendMode.srcIn),
        ),
      );
    }

    return icons;
  }

  Widget _buildPlaceName(BuildContext context, AppTheme theme) {
    return Row(
      children: [
        Expanded(
          child: Text(
            model.placeName,
            style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceAddress(BuildContext context, AppTheme theme) {
    final distanceText = model.distance != null ? ' • ${model.distance}km' : '';
    return Text(
      '${model.shortAddress}$distanceText',
      style: theme.typo.body2.copyWith(
        color: theme.color.textSecondary,
        fontWeight: FontWeight.w500,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  // 예약 상태 표시 제거됨

  /// 자녀 섹션 (로그인 여부에 따라 아바타 또는 프롬프트 표시)
  Widget _buildCompactChildrenSection(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
  ) {
    final isLoggedIn = ref.watch(authNotifierProvider).valueOrNull == true;
    final children = ref.watch(childProfileNotifierProvider);

    if (!isLoggedIn || children.isEmpty) {
      return _buildCompactLoginPrompt(context, ref, theme);
    }

    final aiAnalysis = model.aiAnalysis;
    if (aiAnalysis == null) {
      return const SizedBox.shrink();
    }

    final scores =
        RecommendationCalculationService.calculatePlaceRecommendation(
          children,
          aiAnalysis,
        );

    return ChildRecommendationOverlay(scores: scores, isHorizontal: true);
  }

  /// 우하단에 컴팩트한 로그인 프롬프트 (간소화된 디자인)
  Widget _buildCompactLoginPrompt(
    BuildContext context,
    WidgetRef ref,
    AppTheme theme,
  ) {
    return GestureDetector(
      onTap: () => _showLoginPrompt(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              Assets.images.children.avatars.female.f31.path,
              width: 28,
              height: 28,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: theme.color.hintBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.child_care,
                    color: theme.color.textSecondary,
                    size: 14,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '자녀등록',
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 로그인/자녀등록 프롬프트 처리
  void _showLoginPrompt(BuildContext context) {
    final ref = ProviderScope.containerOf(context);
    final isLoggedIn = ref.read(authNotifierProvider).valueOrNull == true;

    if (!isLoggedIn) {
      // 로그인 안했으면 로그인 다이얼로그
      showDialog(
        context: context,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: const LoginPromptWidget(
            context: LoginPromptContext.personalFeatures,
            customTitle: '내 아이 맞춤 추천을 받아보세요!',
            customSubtitle: '아이 정보를 등록하고 개인화된 박물관 추천 점수를 확인해보세요',
            showCancelButton: true,
            hasBackground: false,
          ),
        ),
      );
    } else {
      // 로그인했는데 자녀 없으면 자녀 등록 화면으로 이동
      context.pushNamed(ChildProfileInputScreen.routeName);
    }
  }
}
