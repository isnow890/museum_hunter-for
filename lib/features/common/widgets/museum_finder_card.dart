import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../mypage/models/child_profile.dart';
import '../../places/ui/components/image_with_overlay_pill.dart';
import '../../places/ui/components/one_word_text.dart';
import '../../details/screens/details_screen.dart';
import '../../library/providers/library_provider.dart';
import '../../../core/ui/common/common_card.dart';
import '../../library/screens/library_detail_screen.dart';
import '../../map/providers/library_markers_provider.dart';
import '../../../core/utils/place_utils.dart';
import '../../../core/services/analytics/analytics_provider.dart';
import '../../../core/services/analytics/analytics_events.dart';
import '../../curation/services/recommendation_calculation_service.dart';
import '../../mypage/providers/child_profile_provider.dart';
import '../../home/widgets/child_recommendation_overlay.dart';
import '../../places/models/place_ai_analysis_for_recommendation.dart';
import '../../mypage/models/recommendation_scores.dart';
// import 'favorite_small_button.dart';
// import 'visited_small_button.dart';
import '../../visited/providers/visited_notifier_provider.dart';
import '../../favorites/providers/favorite_notifier_provider.dart';

class MuseumFinderCard extends ConsumerStatefulWidget {
  const MuseumFinderCard({
    required this.imageUrl,
    required this.placeNo,
    super.key,
    required this.placeName,
    required this.shortAddress,
    this.distance,
    required this.isForFree,
    required this.placeType,
    required this.isFavorite,
    this.isReservationRequired = false,
    this.isVisited = false,
    this.searchQuery,
    this.onTap,
    this.siteUrl,
    this.showWebsiteButton = false,
    this.oneWord,
    this.aiAnalysis,
    this.recommendationScores,
  });
  final String placeName;
  final String shortAddress;
  final String? distance;
  final String isForFree;
  final int placeNo;
  final int placeType;
  final String imageUrl;
  final bool isFavorite;
  final bool isReservationRequired;
  final bool isVisited;
  final String? searchQuery;
  final Future<void> Function()? onTap;
  final String? siteUrl;
  final bool showWebsiteButton;
  final String? oneWord;
  final PlaceAiAnalysisForRecommendation? aiAnalysis;
  final RecommendationScores? recommendationScores;

  bool get isFree => isForFree == 'A';

  @override
  ConsumerState<MuseumFinderCard> createState() => _MuseumFinderCardState();
}

class _MuseumFinderCardState extends ConsumerState<MuseumFinderCard> {
  @override
  void initState() {
    super.initState();

    // 컴포넌트 로드 시점에 상태 동기화
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final visitedState = ref.read(visitedStateProvider);
        if (!visitedState.containsKey(widget.placeNo)) {
          ref
              .read(visitedStateProvider.notifier)
              .setVisited(widget.placeNo, false);
        }

        final favoriteFlags = ref.read(favoriteFlagsProvider);
        if (!favoriteFlags.containsKey(widget.placeNo)) {
          ref
              .read(favoriteListProvider.notifier)
              .setFavoriteFlag(widget.placeNo, widget.isFavorite);
        }
      }
    });
  }

  void _navigateToDetails(BuildContext context) async {
    // onTap 콜백이 있으면 먼저 실행 (검색어 저장 등)
    if (widget.onTap != null) {
      await widget.onTap!();
    }

    // 다음 프레임에서 네비게이션 실행하여 "Build scheduled during frame" 오류 방지
    if (context.mounted) {
      // Analytics: museum_viewed (source inferred)
      final source =
          (widget.searchQuery != null && widget.searchQuery!.isNotEmpty)
          ? 'search'
          : 'list';
      // ignore: unawaited_futures
      ref
          .read(analyticsServiceProvider)
          .logEvent(
            AnalyticsEvents.museumViewed,
            params: {
              AnalyticsParams.museumId: widget.placeNo.toString(),
              AnalyticsParams.source: source,
            },
          );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;

        if (widget.placeType == 7) {
          final librariesAsync = ref.read(librariesProvider);
          final libraries = librariesAsync.valueOrNull;
          if (libraries != null) {
            final targetServerId = widget.placeNo.isNegative
                ? -widget.placeNo
                : widget.placeNo;
            final library = libraries.firstWhereOrNull(
              (item) => item.serverId == targetServerId,
            );
            if (library != null) {
              final markerData = LibraryMarkerData(library: library);
              context.pushNamed(
                LibraryDetailScreen.routeName,
                extra: markerData.toLibraryBookInfoModel(
                  distanceKm: double.tryParse(widget.distance ?? ''),
                ),
              );
              return;
            }
          }
          debugPrint(
            '[MuseumFinderCard] 도서관 상세 정보를 찾지 못했습니다: ${widget.placeName}',
          );
          return;
        }

        context.pushNamed(
          DetailsScreen.routeName,
          pathParameters: {'placeNo': widget.placeNo.toString()},
        );
      });
    }
  }

  /// 이미지 오버레이 pill 위젯 (예약필요, 가본곳)
  Widget? _buildOverlayPills(AppTheme theme) {
    final hasReservation = widget.isReservationRequired;
    final hasVisited = widget.isVisited;

    if (!hasReservation && !hasVisited) {
      return null;
    }

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        if (hasReservation)
          Container(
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
          ),
        // if (hasVisited)
        //   Container(
        //     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        //     decoration: BoxDecoration(
        //       color: theme.color.textPrimary.withValues(alpha: 0.7),
        //       borderRadius: BorderRadius.circular(4),
        //     ),
        //     child: Row(
        //       mainAxisSize: MainAxisSize.min,
        //       children: [
        //         Image.asset(
        //           Assets.images.places.mini.visitedMini.path,
        //           width: 12,
        //           height: 12,
        //         ),
        //         const SizedBox(width: 4),
        //         Text(
        //           '가본곳',
        //           style: theme.typo.body2.copyWith(
        //             color: theme.color.onPrimary,
        //             fontSize: 10,
        //             fontWeight: FontWeight.w600,
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
      ],
    );
  }

  Widget _buildHighlightedText(
    String text,
    String? query,
    TextStyle style, {
    int? maxLines,
    TextOverflow overflow = TextOverflow.ellipsis,
  }) {
    if (query == null || query.isEmpty) {
      return Text(text, style: style, maxLines: maxLines, overflow: overflow);
    }

    final lowercaseText = text.toLowerCase();
    final lowercaseQuery = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final index = lowercaseText.indexOf(lowercaseQuery, start);
      if (index == -1) {
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start), style: style));
        }
        break;
      }

      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index), style: style));
      }

      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: style.copyWith(
            backgroundColor: Colors.orange.withValues(alpha: 0.3),
            color: style.color,
          ),
        ),
      );

      start = index + query.length;
    }

    return RichText(
      text: TextSpan(children: spans),
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final children = ref.watch(childProfileNotifierProvider);

    final overlayScores = _calculateOverlayScores(children);

    return Container(
      margin: EdgeInsets.only(bottom: theme.spacing.small),
      child: Stack(
        children: [
          _buildCard(context, theme),
          if (overlayScores != null && overlayScores.perChild.isNotEmpty)
            Positioned(
              right: theme.spacing.small,
              bottom: theme.spacing.small,
              child: ChildRecommendationOverlay(scores: overlayScores),
            ),
        ],
      ),
    );
  }

  RecommendationScores? _calculateOverlayScores(List<ChildProfile> children) {
    if (widget.recommendationScores != null) {
      return widget.recommendationScores;
    }
    if (widget.aiAnalysis != null && children.isNotEmpty) {
      return RecommendationCalculationService.calculatePlaceRecommendation(
        children,
        widget.aiAnalysis!,
      );
    }
    return null;
  }

  Widget _buildCard(BuildContext context, AppTheme theme) {
    return GestureDetector(
      onTap: () => _navigateToDetails(context),
      child: CommonCard(
        backgroundColor: theme.color.onSurface,
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.extraSmall,
          vertical: theme.spacing.small,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildImageSection(context, theme),
            SizedBox(width: theme.spacing.medium),
            Expanded(child: _buildContentSection(theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection(BuildContext context, AppTheme theme) {
    return ImageWithOverlayPill(
      imageUrl: widget.imageUrl,
      width: 80,
      height: 90,
      customOverlayWidget: _buildOverlayPills(theme),
      onTap: () => _navigateToDetails(context),
    );
  }

  Widget _buildContentSection(AppTheme theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPlaceTypeRow(theme),
        _buildOneWordSection(theme),
        _buildPlaceName(theme),
        SizedBox(height: theme.spacing.extraSmall),
        _buildAddress(theme),
        _buildDistance(theme),
        SizedBox(height: theme.spacing.medium),
      ],
    );
  }

  Widget _buildPlaceTypeRow(AppTheme theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          getPlaceTypeImagePath(widget.placeType),
          width: 16,
          height: 16,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.location_on,
              size: 16,
              color: theme.color.textSecondary,
            );
          },
        ),
        SizedBox(width: theme.spacing.extraSmall),
        _buildPlaceTypeText(theme),
      ],
    );
  }

  Widget _buildPlaceTypeText(AppTheme theme) {
    if (widget.searchQuery != null && widget.searchQuery!.isNotEmpty) {
      return _buildHighlightedText(
        getPlaceTypeName(widget.placeType),
        widget.searchQuery,
        theme.typo.body2.copyWith(color: theme.color.textSecondary),
        maxLines: 1,
      );
    }
    return Text(
      getPlaceTypeName(widget.placeType),
      style: theme.typo.body2.copyWith(
        color: theme.color.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildOneWordSection(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OneWordText(
          oneWord: widget.oneWord,
          textStyle: theme.typo.body2.copyWith(
            color: theme.color.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (widget.oneWord != null && widget.oneWord!.isNotEmpty)
          SizedBox(height: theme.spacing.extraSmall),
      ],
    );
  }

  Widget _buildPlaceName(AppTheme theme) {
    return _buildHighlightedText(
      widget.placeName,
      widget.searchQuery,
      theme.typo.body1.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.color.textPrimary,
      ),
      maxLines: 2,
    );
  }

  Widget _buildAddress(AppTheme theme) {
    return Text(
      widget.shortAddress,
      style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildDistance(AppTheme theme) {
    if (widget.distance == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: theme.spacing.extraSmall),
        Text(
          '${widget.distance}km',
          style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
        ),
      ],
    );
  }
}
