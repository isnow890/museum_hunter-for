import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../finder/providers/visible_places_provider.dart';

/// 지도 상태 관리를 담당하는 서비스 클래스
class MapStateService {
  final WidgetRef ref;

  bool _isMapReady = false;

  MapStateService({required this.ref});

  /// 지도 준비 상태 getter
  bool get isMapReady => _isMapReady;

  /// 지도 준비 상태 setter
  set isMapReady(bool value) {
    _isMapReady = value;
  }

  /// 지도에 표시되는 영역을 업데이트합니다.
  Future<void> updateVisibleRegion(GoogleMapController mapController) async {
    if (!_isMapReady) return;

    try {
      // Google Maps에서 가시 영역 가져오기
      final bounds = await mapController.getVisibleRegion();

      debugPrint(
        '[MapState] Google Maps 가시 영역: SW(${bounds.southwest.latitude}, ${bounds.southwest.longitude}) NE(${bounds.northeast.latitude}, ${bounds.northeast.longitude})',
      );

      // 가시 영역 업데이트 - Google Maps LatLngBounds 직접 사용
      ref.read(visiblePlacesProvider.notifier).updateVisibleRegion(bounds);

      debugPrint('[MapState] 가시 영역 업데이트 완료');
    } catch (e) {
      debugPrint('[MapState] 지도 가시 영역 업데이트 오류: $e');
    }
  }

  /// 지도 컨트롤러가 준비되었을 때 호출되는 메서드
  void onMapControllerReady(GoogleMapController controller) {
    debugPrint('[MapState] 지도 컨트롤러 생성 완료');
    _isMapReady = true;
  }

  /// 지도 초기화 지연 후 호출되는 메서드
  Future<void> onMapInitializationComplete({
    required bool isMounted,
    required VoidCallback onUpdateMarkers,
    required VoidCallback onUpdateVisibleRegion,
  }) async {
    if (!isMounted) return;
    debugPrint('[MapState] 지도 준비 완료 즉시 초기화 시작');
    // 프레임 동기화를 위해 PostFrameCallback만 사용 (임의 지연 없음)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        onUpdateMarkers();
        onUpdateVisibleRegion();
      } catch (e) {
        debugPrint('[MapState] 초기 업데이트 오류: $e');
      }
    });
  }

  /// 위젯이 업데이트되었을 때 필요한 처리
  void onWidgetUpdate({
    required bool isSearchModeChanged,
    required VoidCallback onUpdateAllMarkers,
  }) {
    if (isSearchModeChanged) {
      onUpdateAllMarkers();
    }
  }
}
