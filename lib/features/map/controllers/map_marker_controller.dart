import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../details/screens/details_screen.dart';

/// 지도 마커를 관리하는 컨트롤러 클래스 (Google Maps용)
///
/// 마커 생성, 제거, 업데이트 등의 기능을 담당합니다.
class MapMarkerController {
  final BuildContext context;
  final WidgetRef ref;
  bool _isInitialMarkerUpdateDone = false;

  /// 마커 컨트롤러 생성자
  MapMarkerController(this.context, this.ref);

  /// 초기 마커 업데이트가 완료되었는지 여부
  bool get isInitialMarkerUpdateDone => _isInitialMarkerUpdateDone;

  /// 초기 마커 업데이트 완료 상태를 설정합니다.
  void setInitialMarkerUpdateDone() {
    _isInitialMarkerUpdateDone = true;
  }

  /// Google Maps에서는 클러스터링을 다르게 처리합니다.
  /// 현재는 기본 마커만 지원하고, 나중에 google_maps_cluster_manager를 사용할 예정입니다.

  /// 모든 마커를 제거합니다 (Google Maps용)
  Future<void> clearAllMarkers(GoogleMapController mapController) async {
    try {
      debugPrint('[MapMarkerController] Google Maps 마커 제거 시작');
      // Google Maps에서는 마커를 직접 제거하는 대신
      // 빈 마커 세트를 사용하여 마커를 제거합니다.
      // 이는 IntegratedMap에서 setState를 통해 처리됩니다.
      debugPrint('[MapMarkerController] Google Maps 마커 제거 완료');
    } catch (e) {
      debugPrint('[MapMarkerController] 마커 제거 중 오류: $e');
    }
  }

  /// 장소 상세 페이지로 이동합니다.
  void navigateToDetails(int placeNo) {
    try {
      context.pushNamed(
        DetailsScreen.routeName,
        pathParameters: {'placeNo': placeNo.toString()},
      );
    } catch (e) {
      debugPrint('상세 페이지 이동 실패: $e');
    }
  }
}
