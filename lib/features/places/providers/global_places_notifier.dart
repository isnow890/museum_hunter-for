import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/location_constants.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../../core/utils/place_utils.dart';
import '../../../core/exceptions/app_exception.dart';
import '../../auth/providers/global_notifier_provider.dart';
import '../models/places.dart';
import '../repositories/place_repository.dart';

part 'global_places_notifier.g.dart';

@Riverpod(keepAlive: true)
class GlobalPlacesNotifier extends _$GlobalPlacesNotifier {
  bool _inFlight = false;
  DateTime? _lastFetchAt;

  @override
  Future<List<FetchPlacesResponse>> build() async {
    // 위치 정보 변경을 감지하여 자동 갱신
    ref.listen(myLocationNotifierProvider, (previous, next) {
      if (previous?.value?.position != next.value?.position &&
          next.value?.isLocationReady == true) {
        // 위치 변경 → 데이터 갱신
        Future.microtask(() => fetchPlaces());
      }
    });

    return fetchPlaces();
  }

  Future<List<FetchPlacesResponse>> fetchPlaces({
    double? latitude,
    double? longitude,
  }) async {
    // 중복 호출 방지: 최근 500ms 내 중복 호출 또는 로딩 중이면 스킵
    final now = DateTime.now();
    if (_inFlight ||
        (_lastFetchAt != null &&
            now.difference(_lastFetchAt!) <
                const Duration(milliseconds: 500))) {
      if (state.hasValue) return state.value!;
      if (state.isLoading) return await future;
    }

    _inFlight = true;
    _lastFetchAt = now;
    state = const AsyncLoading();

    final result = await AsyncValue.guard(() async {
      // Repository 가져오기
      final repo = ref.read(placeRepositoryProvider);
      final global = ref.read(globalNotifierProvider);

      // 위치 정보 확인
      final locationState = ref.read(myLocationNotifierProvider).valueOrNull;

      // 좌표 결정 (파라미터 > 현재 위치 > 기본 위치)
      final lat = latitude ??
          locationState?.position.latitude ??
          LocationConstants.defaultLocation.latitude;
      final lng = longitude ??
          locationState?.position.longitude ??
          LocationConstants.defaultLocation.longitude;

      if (kDebugMode) {
        debugPrint('[GlobalPlaces] 조회 시작 - lat:$lat, lng:$lng');
      }

      // API 호출
      final response = await repo.fetchPlaces(
        uid: global?.uid, // 로그인 시에만 전달 (즐겨찾기/방문 정보)
        latitude: lat,
        longitude: lng,
        limit: 3000,
        placeTypes: supportedPlaceTypesString,
      );

      // 응답 검증
      if (!response.isSuccess || response.data == null) {
        throw AppException(response.message ?? '장소 목록을 불러오는데 실패했습니다.');
      }

      final places = response.data!.places;

      if (kDebugMode) {
        debugPrint('[GlobalPlaces] 조회 완료: ${places.length}개');
      }

      // 거리 기준 정렬 (백엔드에서 계산된 distance 사용)
      final sortedPlaces = List<FetchPlacesResponse>.from(places)
        ..sort((a, b) => (a.distance ?? 0).compareTo(b.distance ?? 0));

      return sortedPlaces;
    });

    state = result;
    _inFlight = false;
    return result.value!;
  }

  Future<void> updateFavoriteStatus(int placeNo, bool isFavorite) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      if (!state.hasValue) {
        throw const AppException('장소 데이터가 없습니다.');
      }

      final currentPlaces = state.value!;

      // 즐겨찾기 상태 업데이트 시작

      final updatedPlaces = currentPlaces.map((place) {
        if (place.placeNo == placeNo) {
          return place.copyWith(isFavorite: isFavorite);
        }
        return place;
      }).toList()..sort((a, b) => (a.distance ?? 0).compareTo(b.distance ?? 0));

      // 즐겨찾기 상태 업데이트 완료
      return updatedPlaces;
    });
  }
}
