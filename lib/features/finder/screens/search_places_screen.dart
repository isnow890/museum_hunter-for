import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/base/app_card.dart';
import '../../../core/ui/forms/custom_text_form_field.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../core/ui/states/empty_state_widget.dart';
import '../../../gen/assets.gen.dart';
import '../../common/widgets/basic_request_card_widget.dart';
import '../../../core/constants/data.dart';
import '../../common/widgets/place/place_card.dart' as place_card;
import '../../common/widgets/horizontal_section_widget.dart';
import '../../home/providers/famous_places_provider.dart';
import '../../home/models/search_option_model.dart';
import '../../places/models/places.dart';
import '../../common/widgets/async_value_widget.dart';
import '../../common/widgets/museum_finder_card.dart';
import '../../details/screens/details_screen.dart';
import '../providers/search_history_provider.dart';
import '../providers/search_places_provider.dart';
import 'widgets/search_history_section.dart';

class SearchPlacesScreen extends ConsumerStatefulWidget {
  const SearchPlacesScreen({super.key});
  static String get routeName => 'search-places';

  @override
  ConsumerState<SearchPlacesScreen> createState() => _SearchPlacesScreenState();
}

class _SearchPlacesScreenState extends ConsumerState<SearchPlacesScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);

    // 화면이 빌드된 후 자동으로 포커스
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 100), () {
      ref.read(searchQueryProvider.notifier).state = _searchController.text;
    });
  }

  void _onHistoryTermTap(String term) {
    _searchController.text = term;
    ref.read(searchQueryProvider.notifier).state = term;

    // 히스토리에서 선택하면 다시 포커스
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return DefaultLayout.withTitle(
      key: const Key('search_places_screen'),
      title: '찾기',
      canBack: true,
      layout: LayoutConfig(backgroundColor: theme.color.onSurface),
      child: GestureDetector(
        onTap: () {
          if (_focusNode.hasFocus) {
            _focusNode.unfocus();
            FocusScope.of(context).unfocus();
          }
        },
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.large),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchField(theme),
                SizedBox(height: theme.spacing.extraLarge),
                SearchHistorySection(onHistoryTermTap: _onHistoryTermTap),
                SizedBox(height: theme.spacing.small),
                _buildSearchResultsOrPopular(context, theme),
                SizedBox(height: theme.spacing.medium),
                _buildAddPlaceRequestCard(theme),
                SizedBox(height: theme.spacing.extraLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(AppTheme theme) {
    return CustomTextFormField(
      key: const Key('search_field'),
      controller: _searchController,
      focusNode: _focusNode,
      hintText: '장소 이름을 입력해주세요',
      autofocus: true,
    );
  }

  Widget _buildSearchResultsOrPopular(BuildContext context, AppTheme theme) {
    return Consumer(
      builder: (context, ref, child) {
        final searchResult = ref.watch(searchPlacesProvider);
        final searchQuery = ref.watch(searchQueryProvider);

        if (searchQuery.isNotEmpty) {
          return _buildSearchResults(context, theme, searchResult);
        }
        return _buildPopularPlaces(context, theme);
      },
    );
  }

  Widget _buildSearchResults(
    BuildContext context,
    AppTheme theme,
    AsyncValue<List<FetchPlacesResponse>> searchResult,
  ) {
    return AsyncValueWidget<List<FetchPlacesResponse>>(
      value: searchResult,
      onRetry: () => ref.invalidate(searchPlacesProvider),
      loading: _buildSearchResultsSkeleton(theme),
      error: const CustomErrorWidget(null, null),
      dataBuilder: (places) {
        if (places.isEmpty) {
          return const EmptyStateWidget(message: '검색 결과가 없습니다');
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '검색 결과 (${places.length}개)',
              style: theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: theme.spacing.medium),
            ...places.asMap().entries.map((entry) {
              return _buildSearchResultItem(theme, entry.key, entry.value, places.length);
            }),
          ],
        );
      },
    );
  }

  Widget _buildSearchResultItem(
    AppTheme theme,
    int index,
    FetchPlacesResponse place,
    int totalCount,
  ) {
    return Column(
      children: [
        MuseumFinderCard(
          placeName: place.placeName,
          shortAddress: place.shortAddress,
          distance: place.distance?.toString(),
          placeType: place.placeType,
          isForFree: place.isForFree,
          placeNo: place.placeNo,
          imageUrl: place.imageUrl ?? '',
          isFavorite: place.isFavorite,
          oneWord: place.aiAnalysis?.oneWord ?? '',
          aiAnalysis: place.aiAnalysis,
          recommendationScores: place.recommendationScores,
          isReservationRequired: place.isReservationRequired,
          searchQuery: _searchController.text,
          onTap: () async {
            if (_searchController.text.isNotEmpty) {
              await ref
                  .read(searchHistoryProvider.notifier)
                  .addSearchTerm(_searchController.text);
            }
          },
        ),
        if (index < totalCount - 1) SizedBox(height: theme.spacing.small),
      ],
    );
  }

  Widget _buildPopularPlaces(BuildContext context, AppTheme theme) {
    return Consumer(
      builder: (context, ref, child) {
        final famousPlaces = ref.watch(famousPlacesProvider(SortBy.readCount));
        return HorizontalSectionWidget<FetchPlacesResponse>(
          title: '인기 장소',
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

  Widget _buildAddPlaceRequestCard(AppTheme theme) {
    return AppCard(
      type: AppCardType.primary,
      child: BasicRequestCardWidget(
        imageAssetPath: Assets.images.states.notFound.path,
        title: '찾고 있는 곳이 없으신가요?',
        subtitle: '장소 추가를 요청해보세요!',
        urlToGo: REQUEST_ADD_NEW_PLACE_URL,
        buttonText: '장소 추가 요청하기',
      ),
    );
  }

  Widget _buildSearchResultsSkeleton(AppTheme theme) {
    return AppSkeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 검색 결과 헤더 스켈레톤
          Container(
            width: 150,
            height: 24,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          SizedBox(height: theme.spacing.medium),
          // 검색 결과 카드 스켈레톤 5개
          ...List.generate(5, (index) {
            return Column(
              children: [
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: theme.color.cardBackground,
                    borderRadius: theme.shape.md,
                    border: Border.all(
                      color: theme.color.borderColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(theme.spacing.medium),
                    child: Row(
                      children: [
                        // 이미지 스켈레톤
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: theme.color.hintBackground,
                            borderRadius: theme.shape.md,
                          ),
                        ),
                        SizedBox(width: theme.spacing.medium),
                        // 텍스트 영역 스켈레톤
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: double.infinity,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: theme.color.hintBackground,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              SizedBox(height: theme.spacing.small),
                              Container(
                                width: double.infinity,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: theme.color.hintBackground,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              SizedBox(height: theme.spacing.small),
                              Row(
                                children: [
                                  Container(
                                    width: 60,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: theme.color.hintBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  SizedBox(width: theme.spacing.small),
                                  Container(
                                    width: 50,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: theme.color.hintBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (index < 4) SizedBox(height: theme.spacing.small),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }
}
