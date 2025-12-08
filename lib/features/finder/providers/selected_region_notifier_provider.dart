import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'dart:async';
// import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/models/regions.dart';
import '../../common/providers/region_provider.dart';
import '../models/region_state.dart';
import '../../../core/constants/location_constants.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';

part 'selected_region_notifier_provider.g.dart';

/// 선택된 지역 정보를 관리하는 Notifier 프로바이더
@Riverpod(keepAlive: true)
class SelectedRegionNotifier extends _$SelectedRegionNotifier {
  bool _isRefreshingRegion = false;
  // 기본 지역(서울 중구) 상수 및 헬퍼
  static final RegionState _defaultRegion = RegionState(
    selectedRegionName: '서울',
    selectedDistrictName: '중구',
    selectedRegionNo: 1, // 서울 지역번호
    selectedDistrictNo: 2, // 중구 지역번호
    isLocationBased: false,
    latitude: LocationConstants.defaultLocation.latitude,
    longitude: LocationConstants.defaultLocation.longitude,
  );

  RegionState _defaultWithLog(String message) {
    debugPrint('⚠️ [SelectedRegionNotifier] $message - 기본 지역(서울 중구)으로 설정');
    return _defaultRegion;
  }

  void _setDefaultWithLog(String message) {
    debugPrint('⚠️ [SelectedRegionNotifier] $message - 기본 지역(서울 중구)으로 상태 설정');
    state = AsyncValue.data(_defaultRegion);
  }

  // class SelectedRegionNotifier extends AsyncNotifier<RegionState> {
  @override
  FutureOr<RegionState> build() async {
    // 위치 정보 변경을 감지하여 자동 갱신
    ref.listen(myLocationNotifierProvider, (previous, next) {
      if (previous?.value?.position != next.value?.position &&
          next.value?.isLocationReady == true) {
        if (_isRefreshingRegion) {
          debugPrint('⏳ [SelectedRegionNotifier] 지역 갱신 진행 중 - 스킵');
          return;
        }
        debugPrint('🔄 [SelectedRegionNotifier] 위치 정보 변경 감지 - 지역 상태 갱신');
        _refreshRegionState();
      }
    });

    return _initWithCurrentLocation();
  }

  /// 위치 변경시 지역 상태 갱신
  Future<void> _refreshRegionState() async {
    if (_isRefreshingRegion) return;
    _isRefreshingRegion = true;
    try {
      state = const AsyncValue.loading();
      state = await AsyncValue.guard(() async {
        return _initWithCurrentLocation();
      });
    } finally {
      _isRefreshingRegion = false;
    }
  }

  /// 초기화 함수: 현재 위치 기반으로 지역 설정
  Future<RegionState> _initWithCurrentLocation() async {
    try {
      // 위치 정보가 준비될 때까지 대기
      debugPrint('🚀 [SelectedRegionNotifier] 위치 정보 준비 대기 중...');
      final myLocation = await ref.read(myLocationNotifierProvider.future);

      if (!myLocation.isLocationReady) {
        return _defaultWithLog('위치 정보가 아직 준비되지 않음');
      }

      // 위치 권한 상태 재확인
      final locationStatus = await Permission.location.status;

      if (locationStatus != PermissionStatus.granted) {
        return _defaultWithLog('위치 권한 미부여');
      }

      // 현재 위치의 위도/경도 가져오기 (이미 준비된 상태)
      final latitude = myLocation.position.latitude;
      final longitude = myLocation.position.longitude;

      debugPrint(
        '🌍 [SelectedRegionNotifier] 실제 GPS 위치: $latitude, $longitude',
      );

      final currentLocationRegion = await ref.read(
        fetchCurrentLocationProvider.future,
      );

      debugPrint(
        '🌍 [SelectedRegionNotifier] 위치 기반 지역 정보: ${currentLocationRegion?.regionName} ${currentLocationRegion?.currentDistrictName}',
      );

      // 위치 기반 지역 정보가 없으면 서울 중구로 기본 설정
      if (currentLocationRegion == null) {
        return _defaultWithLog('위치 기반 지역 정보를 가져올 수 없음');
      }

      // 지역 정보가 있으면 상태 업데이트
      final newState = RegionState(
        selectedRegionName: currentLocationRegion.regionName,
        selectedDistrictName: currentLocationRegion.currentDistrictName,
        selectedRegionNo: currentLocationRegion.regionNo,
        selectedDistrictNo: currentLocationRegion.currentDistrictNo,
        isLocationBased: true,
        latitude: latitude,
        longitude: longitude,
      );

      debugPrint(
        '현재 위치 기반 지역 설정됨: ${newState.selectedRegionName} ${newState.selectedDistrictName} '
        '(위도: ${newState.latitude}, 경도: ${newState.longitude})',
      );

      return newState;
    } catch (e) {
      // 오류 발생 시 서울 중구로 기본 설정
      return _defaultWithLog('현재 위치 기반 지역 설정 실패: $e');
    }
  }

  /// 공개 메서드: 현재 위치로 재설정
  Future<void> resetToCurrentLocation() async {
    try {
      // 현재 위치 provider 갱신 (캐시 무효화)
      ref.invalidate(fetchCurrentLocationProvider);

      // 현재 위치의 지역 정보 가져오기
      final currentLocationRegion = await ref.read(
        fetchCurrentLocationProvider.future,
      );

      // 현재 위치의 위도/경도 가져오기
      final myLocation = await ref.read(myLocationNotifierProvider.future);
      final latitude = myLocation.position.latitude;
      final longitude = myLocation.position.longitude;

      // 지역 정보가 있으면 상태 업데이트
      final newState = RegionState(
        selectedRegionName: currentLocationRegion?.regionName,
        selectedDistrictName: currentLocationRegion?.currentDistrictName,
        selectedRegionNo: currentLocationRegion?.regionNo,
        selectedDistrictNo: currentLocationRegion?.currentDistrictNo,
        isLocationBased: true,
        latitude: latitude,
        longitude: longitude,
      );

      // 상태 업데이트
      state = AsyncValue.data(newState);

      debugPrint(
        '현재 위치 기반 지역 설정됨: ${newState.selectedRegionName} ${newState.selectedDistrictName} '
        '(위도: ${newState.latitude}, 경도: ${newState.longitude})',
      );
    } catch (e) {
      // 오류 발생 시 기본 좌표 설정 (서울 중구)
      _setDefaultWithLog('현재 위치 기반 지역 설정 실패: $e');
    }
  }

  /// 시/도 변경
  Future<void> changeRegion(String regionName, int regionNo) async {
    final currentState = state.valueOrNull;
    if (currentState == null) return;

    // 시/도만 변경하고 구/군은 선택하지 않음
    state = AsyncValue.data(
      currentState.copyWith(
        selectedRegionName: regionName,
        selectedRegionNo: regionNo,
        selectedDistrictName: null, // 구/군 초기화
        selectedDistrictNo: null, // 구/군 초기화
        isLocationBased: false, // 수동 선택이므로 위치 기반 아님
      ),
    );

    debugPrint('지역 변경됨: $regionName (구/군 선택 대기 중)');
  }

  /// 구/군 변경 - 구/군 단위까지 선택 완료 시에만 업데이트
  Future<void> changeDistrict(String districtName, int districtNo) async {
    final currentState = state.valueOrNull;
    if (currentState == null) return;

    try {
      // 해당 구/군의 위도/경도 정보 가져오기
      final regions = await ref.read(fetchRegionProvider.future);

      if (currentState.selectedRegionNo != null) {
        final selectedRegion = regions.firstWhere(
          (region) => region.regionNo == currentState.selectedRegionNo,
          orElse: () =>
              FetchRegionResponse(regionNo: 0, description: '', districts: []),
        );

        // 선택한 구/군 찾기
        final selectedDistrict = selectedRegion.districts.firstWhere(
          (district) => district.districtNo == districtNo,
          orElse: () => DistrictItem(
            districtNo: 0,
            districtName: '',
            latitude: 0,
            longitude: 0,
            createdAt: DateTime.now(),
          ),
        );

        // 위도/경도 정보가 있으면 함께 업데이트
        if (selectedDistrict.districtNo != 0) {
          debugPrint(
            '상세 지역 선택 완료: ${currentState.selectedRegionName} $districtName '
            '(위도: ${selectedDistrict.latitude}, 경도: ${selectedDistrict.longitude})',
          );

          state = AsyncValue.data(
            currentState.copyWith(
              selectedDistrictName: districtName,
              selectedDistrictNo: districtNo,
              isLocationBased: false,
              latitude: selectedDistrict.latitude,
              longitude: selectedDistrict.longitude,
            ),
          );
          return;
        }
      }

      // 위도/경도 정보를 찾지 못한 경우는 업데이트하지 않음
      debugPrint('상세 지역 선택 실패: 위도/경도 정보를 찾을 수 없습니다');
    } catch (e) {
      debugPrint('상세 지역 선택 중 오류 발생: $e');
    }
  }

  /// 선택된 지역의 구/군 목록 가져오기
  Future<List<DistrictItem>> getDistrictsForSelectedRegion() async {
    final currentState = state.valueOrNull;
    if (currentState?.selectedRegionNo == null) return [];

    try {
      final regions = await ref.read(fetchRegionProvider.future);

      // 선택된 시/도에 해당하는 구/군 목록 필터링
      final selectedRegionData = regions.firstWhere(
        (region) => region.regionNo == currentState!.selectedRegionNo,
        orElse: () =>
            FetchRegionResponse(regionNo: 0, description: '', districts: []),
      );

      return selectedRegionData.districts;
    } catch (e) {
      debugPrint('구/군 목록 가져오기 실패: $e');
      return [];
    }
  }

  // 지역 선택 업데이트
  Future<void> updateSelectedRegion({
    String? regionName,
    String? regionCode,
    String? districtName,
    String? districtCode,
    double? latitude,
    double? longitude,
  }) async {
    // 구/군 단위까지 모두 선택되었을 때만 업데이트
    if (districtName != null &&
        districtCode != null &&
        latitude != null &&
        longitude != null) {
      state = AsyncData(
        RegionState(
          selectedRegionName: regionName,
          selectedRegionNo: int.tryParse(regionCode ?? '0') ?? 0,
          selectedDistrictName: districtName,
          selectedDistrictNo: int.tryParse(districtCode) ?? 0,
          latitude: latitude,
          longitude: longitude,
          isLocationBased: false,
        ),
      );

      debugPrint('지역 선택 완료: $regionName $districtName ($latitude, $longitude)');
    } else {
      // 구/군 단위가 선택되지 않았을 경우 알림만 출력
      debugPrint('지역 선택 진행 중: $regionName - 구/군 단위까지 선택이 필요합니다');
    }
  }
}

/// 간편한 접근을 위한 Provider
final selectedRegionProvider = Provider<RegionState?>((ref) {
  return ref.watch(selectedRegionNotifierProvider).valueOrNull;
});
