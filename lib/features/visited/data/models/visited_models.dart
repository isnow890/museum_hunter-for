import 'package:freezed_annotation/freezed_annotation.dart';

part 'visited_models.freezed.dart';
part 'visited_models.g.dart';

// ========== Request 모델들 ==========

/// 사용자의 방문 기록 추가를 위한 요청 모델입니다.
///
/// 특정 사용자가 특정 장소를 방문했음을 기록할 때 사용됩니다.
@freezed
abstract class AddVisitedRequest with _$AddVisitedRequest {
  /// `AddVisitedRequest`의 팩토리 생성자입니다.
  const factory AddVisitedRequest({
    /// 사용자 고유 ID (UID)
    required String uid,

    /// 방문한 장소의 고유 번호
    required int placeNo,
  }) = _AddVisitedRequest;

  /// JSON 맵으로부터 `AddVisitedRequest` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory AddVisitedRequest.fromJson(Map<String, dynamic> json) =>
      _$AddVisitedRequestFromJson(json);
}

// ========== Response 모델들 ==========

/// 방문한 장소의 상세 데이터를 나타내는 모델입니다.
///
/// 사용자가 방문한 장소의 번호와 방문 일시 정보를 포함합니다.
@freezed
abstract class VisitedItemData with _$VisitedItemData {
  /// `VisitedItemData`의 팩토리 생성자입니다.
  const factory VisitedItemData({
    /// 장소의 고유 번호
    required int placeNo,

    /// 장소를 방문한 일시
    required DateTime createdAt,
  }) = _VisitedItemData;

  /// JSON 맵으로부터 `VisitedItemData` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory VisitedItemData.fromJson(Map<String, dynamic> json) =>
      _$VisitedItemDataFromJson(json);
}

/// 방문한 장소의 상세 정보를 나타내는 모델입니다.
///
/// 장소의 기본 정보와 함께 방문 관련 추가 데이터를 포함합니다.
@freezed
abstract class VisitedPlaceDetail with _$VisitedPlaceDetail {
  /// `VisitedPlaceDetail`의 팩토리 생성자입니다.
  const factory VisitedPlaceDetail({
    /// 장소의 고유 번호
    required int placeNo,

    /// 장소 타입
    required int placeType,

    /// 짧은 주소
    required String shortAddress,

    /// 장소 이름
    required String placeName,

    /// 전체 주소
    required String address,

    /// 위도
    required double latitude,

    /// 경도
    required double longitude,

    /// 예약 필요 여부
    required bool isReservationRequired,

    /// 무료 입장 여부
    required String isForFree,

    /// 즐겨찾기 여부
    required bool isFavorite,

    /// 이미지 URL
    required String? imageUrl,

    /// 현재 위치로부터의 거리
    required double? distance,

    required String? rating,
  }) = _VisitedPlaceDetail;

  /// JSON 맵으로부터 `VisitedPlaceDetail` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory VisitedPlaceDetail.fromJson(Map<String, dynamic> json) =>
      _$VisitedPlaceDetailFromJson(json);
}

/// 날짜별 방문한 장소들의 그룹을 나타내는 모델입니다.
///
/// 특정 날짜에 방문한 장소들의 목록을 포함합니다.
@freezed
abstract class VisitedGroupByDate with _$VisitedGroupByDate {
  /// `VisitedGroupByDate`의 팩토리 생성자입니다.
  const factory VisitedGroupByDate({
    /// 방문 날짜
    required DateTime createdAt,

    /// 해당 날짜에 방문한 장소들의 목록
    required List<VisitedPlaceDetail> places,
  }) = _VisitedGroupByDate;

  /// JSON 맵으로부터 `VisitedGroupByDate` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory VisitedGroupByDate.fromJson(Map<String, dynamic> json) =>
      _$VisitedGroupByDateFromJson(json);
}
