import 'package:google_maps_flutter/google_maps_flutter.dart';

/// 위치 관련 공통 상수
class LocationConstants {
  /// 기본 위치 (서울 시청)
  /// 위치 정보를 가져올 수 없을 때 사용
  static const LatLng defaultLocation = LatLng(37.5666102, 126.9783881);

  /// 기본 줌 레벨
  static const double defaultZoom = 14.0;

  /// 상세 보기 줌 레벨
  static const double detailZoom = 17.0;

  /// 근처 장소 검색 반경 (미터)
  static const double nearbySearchRadius = 5000.0;
}
