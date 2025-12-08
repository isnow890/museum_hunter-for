/// PNG 아이콘 경로를 반환합니다 (Material Icons 대신 사용)
String getPlaceTypeImagePath(int placeType) {
  return 'assets/images/places/types/place$placeType.png';
}

/// 미니 사이즈 PNG 아이콘 경로를 반환합니다 (지도 마커 등에 사용)
String getPlaceTypeMiniImagePath(int placeType) {
  return 'assets/images/places/mini/place${placeType}_mini.png';
}

/// 방문 처리된 장소의 미니 아이콘 경로를 반환합니다
String getVisitedPlaceMiniImagePath() {
  return 'assets/images/places/mini/visited_mini.png';
}

String getPlaceTypeName(int placeType) {
  switch (placeType) {
    case 1:
      return '박물관';
    case 2:
      return '과학/천문';
    // case 3:
    //   return '키즈카페';
    case 4:
      return '문화시설';
    case 5:
      return '미술관';
    // case 6:
    //   return '천체관';
    case 7:
      return '도서관';
    default:
      return '기타';
  }
}

/// 기본 지원 장소 타입 목록 (필터에서 사용)
List<int> get supportedPlaceTypes => [1, 2, 4, 5]; // 키즈카페(3), 천체관(6), 도서관(7) 제외

/// 추가 조회에 사용되는 전체 지원 장소 타입 목록
///
/// 도서관(7번)은 Drift 로컬 DB로 관리되므로 API 조회 대상에서 제외합니다.
List<int> get allSupportedPlaceTypes => [1, 2, 4, 5];

/// 장소 타입과 이름 매핑
Map<int, String> get placeTypeMap => {
  for (final type in supportedPlaceTypes) type: getPlaceTypeName(type),
};

/// 기본 지원 타입을 API 쿼리 문자열로 변환
String get supportedPlaceTypesString => supportedPlaceTypes.join(',');

String get allSupportedPlaceTypesString => allSupportedPlaceTypes.join(',');
