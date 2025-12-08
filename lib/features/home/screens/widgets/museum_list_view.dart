import 'dart:async';
import '../../../../core/exceptions/app_exception.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../../../../core/constants/location_constants.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../../core/ui/buttons/common/button.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../places/models/places.dart';
import '../../../places/repositories/place_repository.dart';
import '../../../auth/providers/global_notifier_provider.dart';
import '../../../../core/services/location/my_location_notifier_provider.dart';
import '../../../finder/providers/selected_region_notifier_provider.dart';
import '../../../common/widgets/basic_request_card_widget.dart';
import '../../../../core/constants/data.dart';
import '../../../../core/utils/place_utils.dart';
import '../../../../gen/assets.gen.dart';
import '../../providers/search_option_notifier_provider.dart';
import '../../providers/selected_date_provider.dart';
import '../../models/search_option_model.dart';
import 'helpers/museum_list_item.dart';
import 'helpers/museum_list_listeners.dart';

class SliverMuseumListView extends ConsumerStatefulWidget {
  const SliverMuseumListView({this.onRefreshCallback, super.key});

  /// RefreshIndicator에서 호출할 수 있도록 refresh 함수를 부모에게 전달
  final void Function(VoidCallback refreshFunction)? onRefreshCallback;

  @override
  ConsumerState<SliverMuseumListView> createState() =>
      _SliverMuseumListViewState();
}

class _SliverMuseumListViewState extends ConsumerState<SliverMuseumListView> {
  static const int _itemsPerPage = 10;

  late final PagingController<int, FetchPlacesResponse> _pagingController;
  bool _hasNextPage = true;
  bool _isInitialLoadComplete = false; // 초기 로드 완료 플래그
  Timer? _refreshDebounce;

  @override
  void initState() {
    super.initState();

    _pagingController = PagingController<int, FetchPlacesResponse>(
      getNextPageKey: _getNextPageKey,
      fetchPage: _fetchPage,
    );

    widget.onRefreshCallback?.call(_refreshPagingController);

    // 리스너는 build에서 ref.listen으로 등록합니다.
  }

  int? _getNextPageKey(PagingState<int, FetchPlacesResponse> state) {
    if (state.keys?.isEmpty ?? true) {
      return 1;
    }

    if (!_hasNextPage) {
      return null;
    }

    return (state.keys?.length ?? 0) + 1;
  }

  void _refreshPagingController() {
    if (!mounted) return;

    // 초기 로드 완료 전에는 외부 이벤트로 인한 refresh 무시 (깜빡임 방지)
    if (!_isInitialLoadComplete) {
      return;
    }

    _refreshDebounce?.cancel();
    // 디바운스 시간을 300ms로 증가 (연속된 이벤트 통합하여 깜빡임 방지)
    _refreshDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _hasNextPage = true;
      try {
        _pagingController.refresh();
      } catch (e) {
        // Error handling is done by the PagingController
      }
    });
  }

  Future<List<FetchPlacesResponse>> _fetchPage(int pageKey) async {
    try {
      // 첫 페이지가 아닐 때만 최소 지연 시간 추가 (무한 스크롤 느낌 강화)
      final isFirstPage = pageKey == 1;

      final selectedDay = ref.read(selectedReservationDateProvider);
      final option = await ref.read(searchOptionNotifierProvider.future);
      final repo = await ref.read(placeRepositoryProvider);

      final (latitude, longitude) = _determineLocation();
      final dateString = _formatDate(selectedDay);

      final global = ref.read(globalNotifierProvider);

      // API 호출과 최소 지연을 병렬로 실행 (첫 페이지가 아닐 때만 지연)
      final results = await Future.wait([
        repo.fetchPlaces(
          uid: global?.uid,
          fromDate: dateString,
          toDate: dateString,
          isReservationRequired:
              option.reservationFilter == ReservationFilter.all
              ? null
              : option.reservationFilter == ReservationFilter.required,
          canReservation: option.showOnlyAvailable ? true : null,
          isForFree: option.showOnlyFree ? true : null,
          isFavorite: option.showOnlyFavorite ? true : null,
          excludeVisited: option.excludeVisited ? true : null,
          sortBy: option.sortOrder.name,
          latitude: latitude,
          longitude: longitude,
          page: pageKey,
          limit: _itemsPerPage,
          placeTypes: supportedPlaceTypesString,
        ),
        // 첫 페이지가 아닐 때만 800ms 최소 지연 (무한 스크롤 느낌)
        if (!isFirstPage) Future.delayed(const Duration(milliseconds: 800)),
      ]);

      final response = results[0];

      if (!response.isSuccess || response.data == null) {
        throw AppException(response.message ?? '데이터를 불러오는데 실패했습니다.');
      }

      final places = response.data!.places;
      _hasNextPage = response.data!.meta.hasNextPage;

      // 첫 페이지 로드 완료 시 초기 로드 플래그 해제
      if (isFirstPage && !_isInitialLoadComplete) {
        _isInitialLoadComplete = true;
      }

      return places;
    } catch (error) {
      rethrow;
    }
  }

  (double, double) _determineLocation() {
    final locationState = ref.read(myLocationNotifierProvider).valueOrNull;
    final regionState = ref.read(selectedRegionNotifierProvider).valueOrNull;

    if (locationState == null ||
        !locationState.isLocationReady ||
        (regionState != null &&
            regionState.selectedRegionNo !=
                (locationState.currentDistrictNo ?? 0))) {
      if (regionState == null) {
        return (
          LocationConstants.defaultLocation.latitude,
          LocationConstants.defaultLocation.longitude,
        );
      } else {
        return (regionState.latitude!, regionState.longitude!);
      }
    }

    return (locationState.position.latitude, locationState.position.longitude);
  }

  String _formatDate(DateTime date) {
    return '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
  }

  // listeners moved to helpers

  Widget _buildSkeletonList() {
    final theme = ref.watch(themeServiceProvider);

    return Column(
      children: List.generate(
        5,
        (index) => Padding(
          padding: EdgeInsets.only(bottom: theme.spacing.small),
          child: const _MuseumCardSkeleton(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _refreshDebounce?.cancel();
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    // build 시점에 안전하게 리스너 등록 (자동 해제)
    attachMuseumListListeners(ref, _refreshPagingController);

    return PagingListener<int, FetchPlacesResponse>(
      controller: _pagingController,
      builder: (context, state, fetchNextPage) {
        return PagedSliverList<int, FetchPlacesResponse>(
          state: state,
          fetchNextPage: fetchNextPage,
          builderDelegate: PagedChildBuilderDelegate<FetchPlacesResponse>(
            itemBuilder: (context, place, index) => MuseumListItem(
              place: place,
              index: index,
            ),

            // 첫 페이지 로딩 중
            firstPageProgressIndicatorBuilder: (_) => _buildSkeletonList(),

            // 다음 페이지 로딩 중
            newPageProgressIndicatorBuilder: (_) => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: ListItemLoadingIndicator(),
            ),

            // 첫 페이지 에러
            firstPageErrorIndicatorBuilder: (context) => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('오류가 발생했습니다: ${state.error}'),
                const SizedBox(height: 16),
                Button(
                  text: '다시 시도',
                  iconData: Icons.refresh,
                  onPressed: fetchNextPage,
                ),
              ],
            ),

            // 다음 페이지 에러
            newPageErrorIndicatorBuilder: (context) => Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Button(
                  text: '다시 시도',
                  iconData: Icons.refresh,
                  onPressed: fetchNextPage,
                ),
              ),
            ),

            // 아이템이 없을 때
            noItemsFoundIndicatorBuilder: (_) {
              final option = ref
                  .watch(searchOptionNotifierProvider)
                  .valueOrNull;
              final isReservationFilterApplied = _hasReservationFilter(option);

              return Container(
                color: theme.color.surface,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BasicRequestCardWidget(
                        imageAssetPath: isReservationFilterApplied
                            ? Assets.images.states.cannotReservation.path
                            : Assets.images.states.notFound.path,
                        title: isReservationFilterApplied
                            ? '예약 가능한 곳이 없어요'
                            : '찾고 있는 곳이 없으신가요?',
                        subtitle: isReservationFilterApplied
                            ? '다른 조건으로 검색해보세요'
                            : '장소 추가를 요청해보세요!',
                        urlToGo: REQUEST_ADD_NEW_PLACE_URL,
                        buttonText: '장소 추가 요청하기',
                      ),
                    ],
                  ),
                ),
              );
            },

            // 더 이상 아이템이 없을 때
            noMoreItemsIndicatorBuilder: (_) {
              final option = ref
                  .watch(searchOptionNotifierProvider)
                  .valueOrNull;

              final hasReservationFilter = _hasReservationFilter(option);

              return Column(
                children: [
                  SizedBox(height: theme.spacing.small),
                  BasicRequestCardWidget(
                    imageAssetPath: hasReservationFilter
                        ? Assets.images.states.cannotReservation.path
                        : Assets.images.states.notFound.path,
                    title: hasReservationFilter
                        ? '더 많은 예약 가능한 곳이 없어요'
                        : '더 많은 곳을 추가해드릴게요!',
                    subtitle: hasReservationFilter
                        ? '다른 조건으로 검색해보세요'
                        : '장소 추가를 요청해보세요!',
                    urlToGo: REQUEST_ADD_NEW_PLACE_URL,
                    buttonText: '장소 추가 요청하기',
                  ),
                  SizedBox(height: theme.spacing.small),
                ],
              );
            },
          ),
        );
      },
    );
  }

  bool _hasReservationFilter(SearchOptionModel? option) {
    return option != null &&
        (option.reservationFilter != ReservationFilter.all ||
            option.showOnlyAvailable == true);
  }
}

class _MuseumCardSkeleton extends ConsumerWidget {
  const _MuseumCardSkeleton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return AppSkeletonizer(
      child: AppCard(
        type: AppCardType.primary,
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.medium,
          vertical: theme.spacing.extraSmall,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 100,
              height: 115,
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Icon(
                  Icons.museum,
                  size: 40,
                  color: theme.color.hintBackground,
                ),
              ),
            ),
            SizedBox(width: theme.spacing.medium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '박물관',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.hintBackground,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: theme.spacing.extraSmall),
                  Text(
                    '박물관 이름이 표시됩니다',
                    style: theme.typo.subtitle1.copyWith(
                      color: theme.color.hintBackground,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: theme.spacing.extraSmall),
                  Text(
                    '서울시 종로구 주소',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.hintBackground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: theme.spacing.extraSmall),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '추가 정보',
                          style: theme.typo.body2.copyWith(
                            color: theme.color.hintBackground,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: theme.spacing.small),
                      Text(
                        '1.5km',
                        style: theme.typo.body2.copyWith(
                          color: theme.color.hintBackground,
                          fontSize: 12,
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
    );
  }
}
