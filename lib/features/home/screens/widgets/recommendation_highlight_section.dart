import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/analytics/analytics_provider.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../core/ui/buttons/buttons.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../../gen/assets.gen.dart';
import '../../../auth/providers/global_notifier_provider.dart';
import '../../../auth/screens/login_screen.dart';
import '../../../common/providers/splash_provider.dart';
import '../../../common/widgets/async_value_widget.dart';
import '../../../mypage/providers/child_profile_provider.dart';
import '../../../common/widgets/place/place_card.dart' as place_widgets;
import '../../../details/screens/details_screen.dart';
import '../../../mypage/screens/my_page_screen.dart';
import '../../models/dashboard_recommendation.dart';
import '../../providers/dashboard_recommendation_provider.dart';
import 'compact_overlay_card.dart';

/// 추천 하이라이트 섹션
class RecommendationHighlightSection extends ConsumerStatefulWidget {
  const RecommendationHighlightSection({super.key});

  @override
  ConsumerState<RecommendationHighlightSection> createState() =>
      _RecommendationHighlightSectionState();
}

class _RecommendationHighlightSectionState
    extends ConsumerState<RecommendationHighlightSection> {
  ProviderSubscription<AsyncValue<DashboardRecommendationResponse>>?
      _recommendationSubscription;

  @override
  void initState() {
    super.initState();
    _recommendationSubscription = ref
        .listenManual<AsyncValue<DashboardRecommendationResponse>>(
      dashboardRecommendationProvider,
      _handleRecommendationChange,
    );
    Future.microtask(() {
      if (!mounted) return;
      _handleRecommendationChange(
        null,
        ref.read(dashboardRecommendationProvider),
      );
    });
  }

  @override
  void dispose() {
    _recommendationSubscription?.close();
    super.dispose();
  }

  void _handleRecommendationChange(
    AsyncValue<DashboardRecommendationResponse>? previous,
    AsyncValue<DashboardRecommendationResponse> current,
  ) {
    final currentPlaceNo = current.valueOrNull?.primaryPlace?.placeNo;
    final previousPlaceNo = previous?.valueOrNull?.primaryPlace?.placeNo;

    if (currentPlaceNo != null && currentPlaceNo != previousPlaceNo) {
      Future.microtask(() {
        if (!mounted) return;
        ref
            .read(analyticsServiceProvider)
            .dashboardRecommendationView(placeNo: currentPlaceNo);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '오늘의 추천',
            style: theme.typo.headline6.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: theme.spacing.small),
          _buildRecommendationContent(theme),
        ],
      ),
    );
  }

  Widget _buildRecommendationContent(AppTheme theme) {
    final isSplashCompleted = ref.watch(splashCompletedProvider);
    if (!isSplashCompleted) {
      return _buildRecommendationSkeleton(theme);
    }

    final globalUser = ref.watch(globalNotifierProvider);
    if (globalUser == null) {
      return const _RecommendationGuestCard(isAuthenticated: false);
    }

    final recommendation = ref.watch(dashboardRecommendationProvider);
    return AsyncValueWidget<DashboardRecommendationResponse>(
      value: recommendation,
      onRetry: () => ref.invalidate(dashboardRecommendationProvider),
      loading: _buildRecommendationSkeleton(theme),
      dataBuilder: (data) => _buildRecommendationList(theme, data),
    );
  }

  Widget _buildRecommendationList(
    AppTheme theme,
    DashboardRecommendationResponse data,
  ) {
    final primary = data.primaryPlace;
    if (primary == null) {
      // 자녀가 등록되어 있는지 확인
      final children = ref.watch(childProfileNotifierProvider);
      if (children.isNotEmpty) {
        // 자녀는 있지만 주변에 추천할 장소가 없는 경우
        return const _NoNearbyPlacesCard();
      }
      return const _RecommendationGuestCard(isAuthenticated: true);
    }

    final others = data.places
        .where((place) => place.placeNo != primary.placeNo)
        .toList();

    final random = Random(primary.placeNo);
    others.shuffle(random);
    final limitedOthers = others.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CompactOverlayCard(
          place: primary,
          onTap: () {
            ref
                .read(analyticsServiceProvider)
                .dashboardRecommendationTap(
                  placeNo: primary.placeNo,
                  position: 1,
                  source: 'highlight',
                );
          },
          onChildTap: (profile, item) {
            final childId = item?.childId ?? profile.id ?? -1;
            if (childId <= 0) return;
            ref
                .read(analyticsServiceProvider)
                .dashboardRecommendationChildTap(
                  childId: childId,
                  score: item?.total ?? 0,
                  placeNo: primary.placeNo,
                );
          },
        ),
        if (others.isNotEmpty) ...[
          SizedBox(height: theme.spacing.extraLarge),
          Text(
            '함께 가면 좋을 곳',
            style: theme.typo.headline6.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: theme.spacing.medium),
          _buildOtherRecommendations(theme, limitedOthers),
        ],
      ],
    );
  }

  Widget _buildOtherRecommendations(
    AppTheme theme,
    List<RecommendationPlace> others,
  ) {
    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: others.length,
        separatorBuilder: (_, __) => SizedBox(width: theme.spacing.medium),
        itemBuilder: (context, index) {
          final place = others[index];
          return RepaintBoundary(
            key: ValueKey(place.placeNo),
            child: place_widgets.PlaceCard(
              placeNo: place.placeNo,
              museumName: place.placeName,
              imageUrl: place.imageUrl ?? '',
              shortAddress: place.shortAddress,
              distanceKm: place.distanceKm,
              placeholderAsset: Assets.images.places.types.place1.path,
              onTap: () => _handlePlaceTap(context, place, index + 2),
            ),
          );
        },
      ),
    );
  }

  void _handlePlaceTap(
    BuildContext context,
    RecommendationPlace place,
    int position,
  ) {
    ref.read(analyticsServiceProvider).dashboardRecommendationTap(
          placeNo: place.placeNo,
          position: position,
          source: 'list',
        );
    context.pushNamed(
      DetailsScreen.routeName,
      pathParameters: {
        'placeNo': place.placeNo.toString(),
      },
    );
  }
}

class _RecommendationGuestCard extends ConsumerWidget {
  const _RecommendationGuestCard({required this.isAuthenticated});

  final bool isAuthenticated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return AppCard(
      backgroundColor: theme.color.onSurface,
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Assets.images.auth.welcome.image(width: 80),
            SizedBox(height: theme.spacing.small),
            Text(
              '자녀 정보를 등록하면 맞춤 추천을 볼 수 있어요',
              style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: theme.spacing.extraSmall),
            Text(
              '관심사와 나이에 맞는 장소를 추천해 드립니다.',
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: theme.spacing.medium),
            Button(
              size: ButtonSize.small,
              text: isAuthenticated ? '자녀 등록하기' : '로그인하기',
              onPressed: () {
                if (isAuthenticated) {
                  context.goNamed(MyPageScreen.routeName);
                } else {
                  context.goNamed(LoginScreen.routeName);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 자녀는 등록되어 있지만 주변에 추천할 장소가 없는 경우
class _NoNearbyPlacesCard extends ConsumerWidget {
  const _NoNearbyPlacesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return AppCard(
      backgroundColor: theme.color.onSurface,
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 48,
              color: theme.color.textSecondary,
            ),
            SizedBox(height: theme.spacing.small),
            Text(
              '주변에 추천할 장소가 없습니다',
              style: theme.typo.subtitle1.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: theme.spacing.extraSmall),
            Text(
              '다른 지역을 선택해 보세요',
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildRecommendationSkeleton(AppTheme theme) {
  return AppSkeletonizer(
    enabled: true,
    child: AppCard(
      type: AppCardType.primary,
      padding: EdgeInsets.zero,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: theme.color.hintBackground,
          borderRadius: theme.shape.md,
        ),
        padding: EdgeInsets.all(theme.spacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '아이에게 꼭 맞는 추천 카드',
              style: theme.typo.headline5.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.color.hintBackground,
              ),
            ),
            SizedBox(height: theme.spacing.small),
            Text(
              '로딩 중입니다',
              style: theme.typo.body1.copyWith(
                color: theme.color.hintBackground,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: theme.color.hintBackground,
                      borderRadius: theme.shape.md,
                    ),
                    child: Center(
                      child: Text(
                        '자세히 보기',
                        style: theme.typo.button.copyWith(
                          color: theme.color.hintBackground,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
