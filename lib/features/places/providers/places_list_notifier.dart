import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/location_constants.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../../core/utils/place_utils.dart';
import '../../auth/providers/global_notifier_provider.dart';
import '../../finder/models/region_state.dart';
import '../../finder/providers/selected_region_notifier_provider.dart';
import '../models/places.dart';
import '../repositories/place_repository.dart';
import '../../../core/exceptions/app_exception.dart';

part 'places_list_notifier.g.dart';

// 최초 place provider 호출 여부를 관리하는 StateProvider
final isFirstPlaceLoadProvider = StateProvider<bool>((ref) => true);

// --- PlacesListNotifier ---
@riverpod
class PlacesListNotifier extends _$PlacesListNotifier {
  // 개발 모드에서만 상세 로그를 출력합니다.
  void _v(String message) {
    if (kDebugMode) debugPrint('[PlacesList] ' + message);
  }

  @override
  FutureOr<PaginatedPlacesResponse> build({
    DateTime? fromDate,
    DateTime? toDate,
    bool? isReservationRequired,
    String? query,
    bool? isFavorite,
    bool? canReservation,
    bool? isForFree,
    bool? excludeVisited,
    String? sortBy,
    int? limit,
    String? placeTypes,
    RegionState? regionState,
  }) async {
    // build 메서드 안의 ref.listen은 무한 리빌드를 유발하므로 제거
    // 지역 및 위치 변경 감지는 museum_main.dart에서 외부적으로 처리됨

    // 📝 DEBUG: 중복 호출 파악용 간단 로깅(개발 모드)
    final params =
        'fromDate:${_formatDate(fromDate)}, toDate:${_formatDate(toDate)}, '
        'isReservationRequired:$isReservationRequired, limit:$limit';
    _v('BUILD: $params');

    // 최초 호출 여부 확인
    final isFirstLoad = ref.read(isFirstPlaceLoadProvider);

    // 위치 정보를 valueOrNull로 읽어서 무한 호출 방지
    final locationState = ref.read(myLocationNotifierProvider).valueOrNull;
    _v('위치 상태: ${locationState?.isLocationReady == true ? "준비됨" : "준비안됨"}');

    if (isFirstLoad) {
      // 최초 호출 시에만 지역 상태를 기다림
      _v('최초 호출 - 지역 상태 안정화 대기');
      final regionState = await ref.read(selectedRegionNotifierProvider.future);
      ref.read(isFirstPlaceLoadProvider.notifier).state = false;
      return _fetchPage(
        1,
        regionState: regionState,
        locationResult: locationState,
      );
    } else {
      // 이후 호출은 현재 지역 상태 사용 (watch 대신 read 사용하여 무한 리빌드 방지)
      final regionState = ref.read(selectedRegionNotifierProvider).valueOrNull;
      return _fetchPage(
        1,
        regionState: regionState,
        locationResult: locationState,
      );
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
  }

  Future<PaginatedPlacesResponse> _fetchPage(
    int page, {
    RegionState? regionState,
    MyLocationState? locationResult,
  }) async {
    try {
      final repo = await ref.read(placeRepositoryProvider);
      final global = ref.read(globalNotifierProvider);
      // locationResult는 파라미터로 받아서 사용 (무한 호출 방지)

      late double _latitude;
      late double _longitude;

      // 위치 권한이 없거나 지역이 선택된 경우 지역 좌표 사용
      if (locationResult == null ||
          !locationResult.isLocationReady ||
          (regionState != null &&
              regionState.selectedRegionNo !=
                  (locationResult.currentDistrictNo ?? 0))) {
        // 지역 상태가 없으면 기본 지역(서울 중구) 사용
        if (regionState == null) {
          _latitude = LocationConstants.defaultLocation.latitude;
          _longitude = LocationConstants.defaultLocation.longitude;
          _v('기본 좌표 사용: $_latitude,$_longitude');
        } else {
          _latitude = regionState.latitude!;
          _longitude = regionState.longitude!;
          _v(
            '지역 좌표 사용: $_latitude,$_longitude (${regionState.selectedRegionName})',
          );
        }
      } else {
        _latitude = locationResult.position.latitude;
        _longitude = locationResult.position.longitude;
        _v('GPS 좌표 사용: $_latitude,$_longitude');
      }

      // 📝 DEBUG: Log API call parameters to track duplicates
      final apiParams =
          'uid:${global?.uid}, fromDate:${_formatDate(fromDate)}, '
          'toDate:${_formatDate(toDate)}, isReservationRequired:$isReservationRequired, '
          'excludeVisited:$excludeVisited, page:$page, limit:${limit ?? 5}';
      _v('API 파라미터: $apiParams');

      _v('place/list 호출 - lat:$_latitude, lng:$_longitude, page:$page');

      final sanitizedPlaceTypes = _sanitizePlaceTypes(placeTypes);

      final response = await repo.fetchPlaces(
        uid: global?.uid,
        fromDate: _formatDate(fromDate),
        toDate: _formatDate(toDate),
        isReservationRequired: isReservationRequired,
        query: query,
        isFavorite: isFavorite,
        canReservation: canReservation,
        isForFree: isForFree,
        excludeVisited: excludeVisited,
        sortBy: sortBy,
        latitude: _latitude,
        longitude: _longitude,
        page: page,
        limit: limit ?? 10,
        placeTypes: sanitizedPlaceTypes,
      );

      if (!response.isSuccess || response.data == null) {
        // 오류 로그는 항상 남김
        debugPrint('[PlacesList] 목록 조회 실패: ${response.message}');
        throw AppException(response.message ?? '장소 목록을 불러오는데 실패했습니다.');
      }

      final data = response.data;
      if (data == null) {
        throw const AppException('장소 목록 데이터가 없습니다.');
      }

      return data;
    } catch (e) {
      // 오류 로그는 항상 남김
      debugPrint('[PlacesList] fetchPage 오류: $e');
      rethrow;
    }
  }

  Future<void> fetchNextPage() async {
    final currentState = await future;
    if (!currentState.meta.hasNextPage) return;

    final nextPage = currentState.meta.currentPage + 1;

    state = await AsyncValue.guard(() async {
      final locationState = ref.read(myLocationNotifierProvider).valueOrNull;
      final regionState = ref.read(selectedRegionNotifierProvider).valueOrNull;
      final nextPageData = await _fetchPage(
        nextPage,
        regionState: regionState,
        locationResult: locationState,
      );
      return PaginatedPlacesResponse(
        places: [...currentState.places, ...nextPageData.places],
        meta: nextPageData.meta,
      );
    });
  }

  Future<void> refresh() async {
    _v('Refresh called');

    // 이미 로딩 중이면 중복 호출 방지
    if (state.isLoading) {
      _v('Already loading, skipping refresh');
      return;
    }

    // 새 데이터 로드 (AsyncValue.guard가 자동으로 loading 상태 관리)
    state = await AsyncValue.guard(() async {
      final locationState = ref.read(myLocationNotifierProvider).valueOrNull;
      final regionState = ref.read(selectedRegionNotifierProvider).valueOrNull;
      return _fetchPage(
        1,
        regionState: regionState,
        locationResult: locationState,
      );
    });
  }

  String _sanitizePlaceTypes(String? rawPlaceTypes) {
    final allowed = {for (final type in supportedPlaceTypes) type.toString()};
    final fallback = supportedPlaceTypesString;

    if (rawPlaceTypes == null || rawPlaceTypes.trim().isEmpty) {
      return fallback;
    }

    final deduplicated = <String>{};
    for (final part in rawPlaceTypes.split(',')) {
      final trimmed = part.trim();
      if (trimmed.isEmpty) continue;
      if (allowed.contains(trimmed)) {
        deduplicated.add(trimmed);
      }
    }

    if (deduplicated.isEmpty) {
      return fallback;
    }

    return deduplicated.join(',');
  }
}
