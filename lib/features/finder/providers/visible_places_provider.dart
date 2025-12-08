import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../places/models/places.dart';
import '../../places/providers/place_providers.dart';
import '../../map/providers/library_markers_provider.dart';
import '../../../core/utils/place_utils.dart';
import 'library_toggle_provider.dart';

part 'visible_places_provider.g.dart';

/// Google Maps용 가시 영역 장소 상태 클래스
class VisiblePlacesState {
  final List<FetchPlacesResponse> placesInView;
  final Map<int, bool> selectedFilters;
  final LatLngBounds? visibleRegion;
  final Map<int, String> filterOptions;
  final List<FetchPlacesResponse> filteredPlaces;

  const VisiblePlacesState({
    required this.placesInView,
    required this.selectedFilters,
    this.visibleRegion,
    required this.filterOptions,
    required this.filteredPlaces,
  });

  VisiblePlacesState copyWith({
    List<FetchPlacesResponse>? placesInView,
    Map<int, bool>? selectedFilters,
    LatLngBounds? visibleRegion,
    Map<int, String>? filterOptions,
    List<FetchPlacesResponse>? filteredPlaces,
  }) {
    return VisiblePlacesState(
      placesInView: placesInView ?? this.placesInView,
      selectedFilters: selectedFilters ?? this.selectedFilters,
      visibleRegion: visibleRegion ?? this.visibleRegion,
      filterOptions: filterOptions ?? this.filterOptions,
      filteredPlaces: filteredPlaces ?? this.filteredPlaces,
    );
  }
}

/// Google Maps용 가시 영역 장소 프로바이더
@riverpod
class VisiblePlaces extends _$VisiblePlaces {
  @override
  VisiblePlacesState build() {
    // 초기 필터 상태 설정 - 지원되는 플레이스 타입만
    final initialFilters = <int, bool>{};
    for (int type in supportedPlaceTypes) {
      initialFilters[type] = false;
    }

    // 전체 장소 목록 가져오기
    final placesAsync = ref.watch(globalPlacesNotifierProvider);
    final places = placesAsync.valueOrNull ?? [];

    // 도서관 토글 상태 watch (상태 변경시 rebuild 트리거)
    ref.watch(libraryToggleProvider);
    final libraryMarkersAsync = ref.watch(libraryMarkersProvider);
    final libraryPlaces = libraryMarkersAsync.maybeWhen(
      data: (markers) => markers
          .map((marker) => marker.toFetchPlacesResponse())
          .toList(growable: false),
      orElse: () => const <FetchPlacesResponse>[],
    );

    // 필터 옵션 설정 - place_utils.dart의 함수 사용
    final filterOptions = placeTypeMap;

    // 초기 카테고리 필터 적용 (도서관 토글 상태 포함)
    final categoryFiltered = _applyCategoryFilter(
      places,
      initialFilters,
      libraryPlaces: libraryPlaces,
    );

    // 초기 상태 - 도서관 토글 상태를 고려한 장소 표시
    return VisiblePlacesState(
      placesInView: categoryFiltered,
      selectedFilters: initialFilters,
      filterOptions: filterOptions,
      filteredPlaces: categoryFiltered,
    );
  }

  /// 필터 토글
  void toggleFilter(int placeType) {
    print('[VisiblePlaces] 필터 토글: $placeType');
    final currentFilters = Map<int, bool>.from(state.selectedFilters);
    currentFilters[placeType] = !currentFilters[placeType]!;
    print('[VisiblePlaces] 새로운 필터 상태: $currentFilters');

    // 필터링된 목록 업데이트 (카테고리만/가시영역 반영 둘 다 계산)
    final placesAsync = ref.read(globalPlacesNotifierProvider);
    if (placesAsync.hasValue) {
      final allPlaces = placesAsync.value!;
      final libraryPlaces = ref.read(libraryMarkersProvider).maybeWhen(
        data: (markers) => markers
            .map((marker) => marker.toFetchPlacesResponse())
            .toList(growable: false),
        orElse: () => const <FetchPlacesResponse>[],
      );
      final categoryFiltered = _applyCategoryFilter(
        allPlaces,
        currentFilters,
        libraryPlaces: libraryPlaces,
      );
      final inView = _applyVisibleRegionFilter(
        categoryFiltered,
        state.visibleRegion,
      );
      print('[VisiblePlaces] 카테고리 필터: ${categoryFiltered.length}개, 가시영역 내: ${inView.length}개');
      state = state.copyWith(
        placesInView: inView,
        selectedFilters: currentFilters,
        filteredPlaces: categoryFiltered,
      );
      print('[VisiblePlaces] 상태 업데이트 완료 - 필터 변경');
    }
  }

  /// Google Maps용 가시 영역 업데이트
  void updateVisibleRegion(LatLngBounds visibleRegion) {
    print('[VisiblePlaces] Google Maps 가시 영역 업데이트');
    print(
      '[VisiblePlaces] 영역: SW(${visibleRegion.southwest.latitude}, ${visibleRegion.southwest.longitude}) NE(${visibleRegion.northeast.latitude}, ${visibleRegion.northeast.longitude})',
    );

    final placesAsync = ref.read(globalPlacesNotifierProvider);
    if (placesAsync.hasValue) {
      final allPlaces = placesAsync.value!;
      print('[VisiblePlaces] 전체 장소 수: ${allPlaces.length}');

      // 카테고리만 적용한 목록
      final libraryPlaces = ref.read(libraryMarkersProvider).maybeWhen(
        data: (markers) => markers
            .map((marker) => marker.toFetchPlacesResponse())
            .toList(growable: false),
        orElse: () => const <FetchPlacesResponse>[],
      );
      final categoryFiltered = _applyCategoryFilter(
        allPlaces,
        state.selectedFilters,
        libraryPlaces: libraryPlaces,
      );
      // 가시영역까지 적용한 목록
      final inView = _applyVisibleRegionFilter(
        categoryFiltered,
        visibleRegion,
      );

      print('[VisiblePlaces] 카테고리 필터: ${categoryFiltered.length}개, 가시영역 내: ${inView.length}');

      state = state.copyWith(
        placesInView: inView,
        visibleRegion: visibleRegion,
        filteredPlaces: categoryFiltered,
      );

      print('[VisiblePlaces] 상태 업데이트 완료 - 바텀시트에 표시될 장소 수: ${state.placesInView.length}');
    }
  }

  /// 카테고리 필터만 적용 (도서관 토글 상태 포함)
  List<FetchPlacesResponse> _applyCategoryFilter(
    List<FetchPlacesResponse> places,
    Map<int, bool> filters, {
    required List<FetchPlacesResponse> libraryPlaces,
  }) {
    final isLibraryVisible = ref.read(libraryToggleProvider);
    final basePlaces = List<FetchPlacesResponse>.from(places);

    final combinedLibraries =
        isLibraryVisible ? libraryPlaces : const <FetchPlacesResponse>[];
    
    // 일반 필터가 선택되어 있는 경우
    if (filters.values.any((selected) => selected)) {
      final categoryFiltered = basePlaces
          .where((place) => filters[place.placeType] ?? false)
          .toList();
      
      // 도서관 표시가 활성화되어 있으면 도서관 장소도 추가
      if (isLibraryVisible) {
        categoryFiltered.addAll(combinedLibraries);
      }
      
      return categoryFiltered;
    }
    
    // 필터가 선택되지 않은 경우 - 모든 장소 표시하되 도서관은 토글 상태에 따라
    if (isLibraryVisible) {
      return [...basePlaces, ...combinedLibraries];
    }

    return basePlaces.where((place) => place.placeType != 7).toList();
  }

  /// 가시 영역 필터 적용 (visibleRegion이 없으면 그대로 반환)
  List<FetchPlacesResponse> _applyVisibleRegionFilter(
    List<FetchPlacesResponse> places,
    LatLngBounds? visibleRegion,
  ) {
    if (visibleRegion == null) return places;

    final sw = visibleRegion.southwest;
    final ne = visibleRegion.northeast;
    final south = sw.latitude;
    final west = sw.longitude;
    final north = ne.latitude;
    final east = ne.longitude;

    return places.where((p) {
      final lat = p.latitude;
      final lng = p.longitude;
      return lat >= south && lat <= north && lng >= west && lng <= east;
    }).toList();
  }
}
