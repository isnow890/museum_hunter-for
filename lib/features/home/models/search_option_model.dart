/// 검색 필터 및 정렬 옵션을 정의하는 모델 클래스입니다.
///
/// 사용자가 홈 화면에서 장소를 검색하거나 필터링할 때 사용되는 다양한 옵션들을 캡슐화합니다.
/// `copyWith` 메서드를 통해 불변성을 유지하면서 특정 옵션만 변경할 수 있습니다.
class SearchOptionModel {
  /// 예약 가능한 장소만 표시할지 여부
  final bool showOnlyAvailable;

  /// 무료 장소만 표시할지 여부
  final bool showOnlyFree;

  /// 즐겨찾기에 추가된 장소만 표시할지 여부
  final bool showOnlyFavorite;

  /// 이미 방문한 장소를 검색 결과에서 제외할지 여부
  final bool excludeVisited;

  /// 검색 결과의 정렬 기준
  final SortBy sortOrder;

  /// 예약 필터 옵션
  final ReservationFilter reservationFilter;

  /// `SearchOptionModel`의 새 인스턴스를 생성합니다.
  SearchOptionModel({
    this.showOnlyAvailable = true,
    this.showOnlyFree = false,
    this.showOnlyFavorite = false,
    this.excludeVisited = false,
    this.sortOrder = SortBy.distance,
    this.reservationFilter = ReservationFilter.all,
  });

  /// 현재 `SearchOptionModel`의 상태를 복사하여 새로운 인스턴스를 생성합니다.
  ///
  /// 제공된 인자들로 기존 값을 덮어쓸 수 있으며, `null`인 경우 기존 값을 유지합니다.
  SearchOptionModel copyWith({
    bool? showOnlyAvailable,
    bool? showOnlyFree,
    bool? showOnlyFavorite,
    bool? excludeVisited,
    SortBy? sortOrder,
    ReservationFilter? reservationFilter,
  }) {
    return SearchOptionModel(
      showOnlyAvailable: showOnlyAvailable ?? this.showOnlyAvailable,
      showOnlyFree: showOnlyFree ?? this.showOnlyFree,
      showOnlyFavorite: showOnlyFavorite ?? this.showOnlyFavorite,
      excludeVisited: excludeVisited ?? this.excludeVisited,
      sortOrder: sortOrder ?? this.sortOrder,
      reservationFilter: reservationFilter ?? this.reservationFilter,
    );
  }

  @override
  String toString() {
    return 'SearchOptionModel(showOnlyAvailable: $showOnlyAvailable, showOnlyFree: $showOnlyFree, showOnlyFavorite: $showOnlyFavorite, excludeVisited: $excludeVisited, sortOrder: $sortOrder, reservationFilter: $reservationFilter)';
  }
}

/// 검색 결과 정렬 기준을 정의하는 열거형(enum)입니다.
enum SortBy {
  /// 가나다순 (알파벳순)
  alphabetical,

  /// 거리순
  distance,

  /// 최근 추가된 순
  recently,

  /// 조회수순
  readCount,
  favorite,
}

/// 예약 필터 옵션을 정의하는 열거형(enum)입니다.
enum ReservationFilter {
  /// 모든 장소 (예약 필요/불필요 모두)
  all,

  /// 예약 필요한 장소만
  required,

  /// 예약 불필요한 장소만
  notRequired,
}

extension ReservationFilterExtension on ReservationFilter {
  /// ReservationFilter를 API에서 사용할 bool? 값으로 변환
  bool? get toBoolValue {
    switch (this) {
      case ReservationFilter.all:
        return null;
      case ReservationFilter.required:
        return true;
      case ReservationFilter.notRequired:
        return false;
    }
  }

  /// 화면 표시용 텍스트
  String get displayText {
    switch (this) {
      case ReservationFilter.all:
        return '예약모두';
      case ReservationFilter.required:
        return '예약필요';
      case ReservationFilter.notRequired:
        return '예약불필요';
    }
  }
}
