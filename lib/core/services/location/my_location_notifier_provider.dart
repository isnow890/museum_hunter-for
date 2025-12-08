import 'package:flutter/foundation.dart'; // debugPrint 사용을 위해 추가
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../features/common/repositories/region_repository.dart';
import '../../constants/location_constants.dart';

part 'my_location_notifier_provider.g.dart';

/// 사용자의 현재 위치 정보와 관련된 상태를 관리하는 데이터 클래스입니다.
///
/// 위치 정보(`Position`), 현재 구역 번호(`currentDistrictNo`),
/// 그리고 위치 정보 준비 완료 여부(`isLocationReady`)를 포함합니다.
class MyLocationState {
  /// 사용자의 현재 지리적 위치 (위도, 경도 등)
  final Position position;

  /// 현재 위치에 해당하는 구역 번호
  final int? currentDistrictNo;

  /// 위치 정보가 성공적으로 로드되고 준비되었는지 여부
  final bool isLocationReady;

  /// `MyLocationState`의 새 인스턴스를 생성합니다.
  MyLocationState({
    required this.position,
    this.currentDistrictNo,
    this.isLocationReady = false,
  });

  /// 현재 상태를 복사하여 새로운 `MyLocationState` 인스턴스를 생성합니다.
  ///
  /// 제공된 인자들로 기존 값을 덮어쓸 수 있으며, `null`인 경우 기존 값을 유지합니다.
  MyLocationState copyWith({
    Position? position,
    int? currentDistrictNo,
    bool? isLocationReady,
  }) {
    return MyLocationState(
      position: position ?? this.position,
      currentDistrictNo: currentDistrictNo ?? this.currentDistrictNo,
      isLocationReady: isLocationReady ?? this.isLocationReady,
    );
  }
}

/// 사용자의 위치 정보를 관리하고 제공하는 Notifier 프로바이더입니다.
///
/// 위치 권한 확인, 현재 위치 가져오기, 위치 서비스 활성화 여부 확인 등
/// 위치 관련 복잡한 로직을 처리하며, 앱 전역에서 사용자의 위치 정보에 접근할 수 있도록 합니다.
/// `keepAlive: true`로 설정되어 앱이 실행되는 동안 위치 상태를 계속 유지합니다.
@Riverpod(keepAlive: true)
class MyLocationNotifier extends _$MyLocationNotifier {
  /// 위치 정보를 가져오지 못했을 때 사용될 기본 위치 상태입니다.
  ///
  /// 서울시청의 위도와 경도를 기본값으로 사용합니다.
  MyLocationState get _defaultState => MyLocationState(
    position: Position(
      latitude: LocationConstants.defaultLocation.latitude,
      longitude: LocationConstants.defaultLocation.longitude,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,
      altitudeAccuracy: 0,
      headingAccuracy: 0,
    ),
    currentDistrictNo: null,
  );

  /// Notifier가 처음 생성될 때 호출되며, 초기 위치 정보를 비동기적으로 가져옵니다.
  @override
  FutureOr<MyLocationState> build() {
    return getMyLocation();
  }

  /// 현재 위치 정보를 새로고침합니다.
  ///
  /// 상태를 로딩 중으로 변경한 후 `getMyLocation`을 호출하여 최신 위치를 가져옵니다.
  Future<void> refreshLocation() async {
    state = const AsyncValue.loading();
    await getMyLocation();
  }

  /// 위치 권한이 승인된 후 위치 정보 및 관련 상태들을 갱신합니다.
  ///
  /// 주로 스플래시 화면 등에서 권한 요청 후 호출되어 위치 정보를 다시 가져옵니다.
  Future<void> refreshAfterPermissionGranted() async {
    debugPrint('🔄 [GPS Debug] 권한 승인 후 위치 정보 갱신 시작...');
    state = const AsyncValue.loading();
    await getMyLocation();
    debugPrint('🔄 [GPS Debug] 위치 정보 갱신 완료');
  }

  /// 사용자의 현재 위치 정보를 비동기적으로 가져오는 핵심 메서드입니다.
  ///
  /// 1. 위치 권한 상태를 확인합니다.
  /// 2. 권한이 없으면 기본 위치를 사용합니다.
  /// 3. 권한이 있으면 GPS 서비스 활성화 여부를 확인합니다.
  /// 4. GPS 서비스가 활성화되어 있으면 `Geolocator`를 사용하여 현재 위치를 가져옵니다.
  /// 5. 현재 위치를 가져오지 못하면 마지막으로 알려진 위치를 시도합니다.
  /// 6. 최종 위치 정보와 준비 상태를 포함하는 `MyLocationState`를 반환합니다.

  /// 간단한 위치 확보 - 빠른 시도 후 실패시 마지막 위치 사용
  Future<Position?> _getCurrentPositionFast() async {
    try {
      debugPrint('🔍 [GPS Debug] 현재 위치 빠르게 가져오기...');
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.lowest,
          timeLimit: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      debugPrint('⚠️ [GPS Debug] 현재 위치 실패: $e');

      // 마지막 알려진 위치 시도
      debugPrint('🔍 [GPS Debug] 마지막 알려진 위치 사용...');
      final lastPosition = await Geolocator.getLastKnownPosition();
      if (lastPosition != null) {
        debugPrint('✅ [GPS Debug] 마지막 알려진 위치 사용');
        return lastPosition;
      }

      debugPrint('❌ [GPS Debug] 모든 위치 확보 실패');
      return null;
    }
  }

  FutureOr<MyLocationState> getMyLocation() async {
    debugPrint('🔍 [GPS Debug] getMyLocation 시작');

    final result = await AsyncValue.guard(() async {
      // permission_handler를 사용하여 위치 권한 상태를 직접 확인합니다.
      var locationPermission = await Permission.location.status;
      debugPrint('🔍 [GPS Debug] 위치 권한 상태: $locationPermission');

      // 권한이 없으면 기본 위치를 사용하고 함수를 종료합니다. (권한 요청은 스플래시 화면에서 처리됩니다)
      if (locationPermission != PermissionStatus.granted) {
        debugPrint('🔍 [GPS Debug] 위치 권한이 없음 - 기본 위치 사용');
        return _defaultState;
      }

      Position position = _defaultState.position;
      int? districtNo;

      // 위치 권한이 승인된 경우에만 GPS 서비스 및 위치 가져오기를 시도합니다.
      if (locationPermission == PermissionStatus.granted) {
        debugPrint('🔍 [GPS Debug] 위치 권한 승인됨, GPS 서비스 확인 중...');
        final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
        debugPrint('🔍 [GPS Debug] GPS 서비스 활성화: $isServiceEnabled');

        if (isServiceEnabled) {
          debugPrint('🔍 [GPS Debug] 현재 위치 가져오기 시도...');
          final currentPosition = await _getCurrentPositionFast();

          if (currentPosition != null) {
            position = currentPosition;
            debugPrint(
              '✅ [GPS Debug] 현재 위치 성공: ${position.latitude}, ${position.longitude} (정확도: ${position.accuracy}m)',
            );
            // Try to get district information from coordinates
            try {
              districtNo = await _getDistrictNoFromPosition(
                position.latitude,
                position.longitude,
              );
            } catch (e) {
              debugPrint('⚠️ [GPS Debug] 지역 정보 가져오기 실패: $e');
              // Fall back to default district if reverse geocoding fails
            }
          } else {
            debugPrint('❌ [GPS Debug] 위치 확보 실패 - 기본 위치 사용');
          }
        } else {
          debugPrint('❌ [GPS Debug] GPS 서비스가 비활성화됨 - 설정에서 위치 서비스를 켜주세요');
        }
      } else {
        debugPrint(
          '❌ [GPS Debug] 위치 권한이 거부됨: $locationPermission - 앱 설정에서 위치 권한을 허용해주세요',
        );
      }

      // 위치 권한이 승인된 경우 isLocationReady를 true로 설정
      final isLocationReady = locationPermission == PermissionStatus.granted;

      // 최종 위치 상태를 생성하고 반환합니다.
      final finalState = MyLocationState(
        position: position,
        currentDistrictNo: districtNo,
        isLocationReady: isLocationReady, // 위치 권한 승인 여부에 따라 설정
      );
      debugPrint(
        '🔍 [GPS Debug] 최종 위치: ${finalState.position.latitude}, ${finalState.position.longitude}, 준비 상태: ${finalState.isLocationReady}',
      );
      return finalState;
    });

    // 비동기 결과에 따라 프로바이더의 상태를 업데이트합니다.
    state = result;

    // 결과가 로딩 중이거나 에러인 경우 기본 상태를 반환합니다.
    return result.when(
      data: (data) => data,
      loading: () {
        debugPrint('getMyLocation is still loading in .when');
        return _defaultState;
      },
      error: (error, stack) {
        debugPrint('Error in getMyLocation .when: $error');
        return _defaultState;
      },
    );
  }

  /// 현재 위치의 구역 번호를 업데이트합니다.
  ///
  /// [districtNo]는 업데이트할 구역 번호입니다.
  void updateCurrentDistrictNo(int? districtNo) {
    state = AsyncValue.data(
      state.value!.copyWith(currentDistrictNo: districtNo),
    );
  }

  /// Get district number from coordinates using reverse geocoding
  /// Returns null if unable to determine district
  Future<int?> _getDistrictNoFromPosition(
    double latitude,
    double longitude,
  ) async {
    try {
      debugPrint(
        '🌍 [Geocoding] Attempting reverse geocoding for: $latitude, $longitude',
      );

      // Use the region repository to get district information from coordinates
      final regionRepo = await ref.read(regionRepositoryProvider);
      final response = await regionRepo.fetchCurrentLocationRegion(
        latitude: latitude,
        longitude: longitude,
      );

      if (response.isSuccess && response.data != null) {
        final districtNo = response.data!.currentDistrictNo;
        debugPrint(
          '✅ [Geocoding] Successfully got district number: $districtNo',
        );
        return districtNo;
      } else {
        debugPrint(
          '⚠️ [Geocoding] API response unsuccessful or null: ${response.message}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('❌ [Geocoding] Reverse geocoding failed: $e');
      return null;
    }
  }
}
