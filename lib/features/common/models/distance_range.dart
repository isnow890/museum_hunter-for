/// 주변 장소 검색 시 사용할 거리 범위 옵션
enum DistanceRange {
  m500(500, '500m'),
  km1(1000, '1km'),
  km3(3000, '3km'),
  km5(5000, '5km'),
  km10(10000, '10km'),
  km30(30000, '30km');

  const DistanceRange(this.meters, this.label);

  /// 거리 (미터 단위)
  final int meters;

  /// UI에 표시할 라벨
  final String label;

  /// 기본값: 5km
  static const DistanceRange defaultValue = DistanceRange.km5;

  /// 모든 옵션 목록
  static List<DistanceRange> get allOptions => DistanceRange.values;

  /// meters 값으로 DistanceRange 찾기
  static DistanceRange fromMeters(int meters) {
    return DistanceRange.values.firstWhere(
      (e) => e.meters == meters,
      orElse: () => DistanceRange.defaultValue,
    );
  }
}
