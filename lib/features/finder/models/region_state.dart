/// 사용자가 선택한 지역 정보를 담는 모델 클래스입니다.
///
/// 검색 및 필터링 기능에서 사용자의 현재 위치 또는 선택된 특정 지역의 정보를
/// 체계적으로 관리하기 위해 사용됩니다.
/// `copyWith` 메서드를 통해 불변성을 유지하면서 특정 필드만 업데이트할 수 있습니다.
class RegionState {
  /// 선택된 시/도 이름 (예: "서울특별시")
  final String? selectedRegionName;
  /// 선택된 구/군 이름 (예: "강남구")
  final String? selectedDistrictName;
  /// 선택된 시/도의 고유 번호
  final int? selectedRegionNo;
  /// 선택된 구/군의 고유 번호
  final int? selectedDistrictNo;
  /// 현재 위치 기반으로 지역이 설정되었는지 여부
  final bool isLocationBased;
  /// 선택된 지역의 위도
  final double? latitude;
  /// 선택된 지역의 경도
  final double? longitude;

  /// `RegionState`의 새 인스턴스를 생성합니다.
  const RegionState({
    this.selectedRegionName,
    this.selectedDistrictName,
    this.selectedRegionNo,
    this.selectedDistrictNo,
    this.isLocationBased = true,
    this.latitude,
    this.longitude,
  });

  /// 현재 `RegionState`의 상태를 복사하여 새로운 인스턴스를 생성합니다.
  ///
  /// 제공된 인자들로 기존 값을 덮어쓸 수 있으며, `null`인 경우 기존 값을 유지합니다.
  RegionState copyWith({
    String? selectedRegionName,
    String? selectedDistrictName,
    int? selectedRegionNo,
    int? selectedDistrictNo,
    bool? isLocationBased,
    double? latitude,
    double? longitude,
  }) {
    return RegionState(
      selectedRegionName: selectedRegionName ?? this.selectedRegionName,
      selectedDistrictName: selectedDistrictName ?? this.selectedDistrictName,
      selectedRegionNo: selectedRegionNo ?? this.selectedRegionNo,
      selectedDistrictNo: selectedDistrictNo ?? this.selectedDistrictNo,
      isLocationBased: isLocationBased ?? this.isLocationBased,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
