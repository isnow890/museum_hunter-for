import 'package:freezed_annotation/freezed_annotation.dart';

// AI 분석 모델 export

part 'details.freezed.dart';
part 'details.g.dart';

// ========== Response 모델들 ==========

/// 특정 장소의 근처 추천 장소 정보를 담는 응답 모델입니다.
///

/// 특정 장소의 예약 가능 상태 정보를 담는 응답 모델입니다.
///
/// [seq]를 통해 고유하게 식별되며, 예약 가능 여부, 알림 설정 여부,
/// 예약 URL 및 상세 시간대 정보([TimeSlot])를 포함합니다.
@freezed
abstract class FetchReservationStatusResponse
    with _$FetchReservationStatusResponse {
  /// `FetchReservationStatusResponse`의 팩토리 생성자입니다.
  factory FetchReservationStatusResponse({
    /// 예약 항목의 고유 시퀀스 번호
    required int seq,

    /// 예약 섹션의 이름 (예: "일반 예약", "단체 예약")
    required String sectionName,

    /// 예약 가능 여부
    required bool canReservation,

    /// 알림 설정 가능 여부
    required bool isNotificationEnabled,

    /// 예약 페이지 URL
    required String reservationUrl,

    /// 마지막 업데이트 일시
    DateTime? updatedAt,

    /// 예약 가능한 상세 시간대 목록
    List<TimeSlot>? details,
  }) = _FetchReservationStatusResponse;

  /// JSON 맵으로부터 `FetchReservationStatusResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory FetchReservationStatusResponse.fromJson(Map<String, dynamic> json) =>
      _$FetchReservationStatusResponseFromJson(json);
}

/// 예약 캘린더의 날짜별 예약 가능 여부 정보를 담는 응답 모델입니다.
///
/// 특정 날짜([date])에 예약이 가능한지 여부([canReservation])를 나타냅니다.
@freezed
abstract class FetchReservationCalendarResponse
    with _$FetchReservationCalendarResponse {
  /// `FetchReservationCalendarResponse`의 팩토리 생성자입니다.
  factory FetchReservationCalendarResponse({
    /// 날짜 (YYYY-MM-DD 형식의 문자열)
    required String date,

    /// 해당 날짜에 예약 가능 여부
    required bool canReservation,
  }) = _FetchReservationCalendarResponse;

  /// JSON 맵으로부터 `FetchReservationCalendarResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory FetchReservationCalendarResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$FetchReservationCalendarResponseFromJson(json);
}

/// 구글 플레이스 API를 통해 가져온 근처 장소 정보를 담는 응답 모델입니다.
///
/// 장소의 고유 번호, 이름, 위치, 평점, 사진 URL 등 상세 정보를 포함합니다.
@freezed
abstract class FetchGoogleNearbysResponse with _$FetchGoogleNearbysResponse {
  /// `FetchGoogleNearbysResponse`의 팩토리 생성자입니다.
  factory FetchGoogleNearbysResponse({
    /// 장소의 고유 번호
    required int placeNo,

    /// 근처 장소의 고유 번호
    required int nearbyNo,

    /// 장소의 타입 (예: 'restaurant', 'cafe')
    required String placeType,

    /// 평점
    double? rating,

    /// 위도
    required double latitude,

    /// 경도
    required double longitude,

    /// 사용자 평점 개수
    int? userRatingCount,

    /// 표시 이름
    required String displayName,

    /// 현재 위치로부터의 거리
    double? distance,

    /// 사진 URL 목록
    List<String>? photoUrls,

    /// 전체 주소
    required String formattedAddress,

    /// 짧은 주소
    required String shortAddress,
  }) = _FetchGoogleNearbysResponse;

  /// JSON 맵으로부터 `FetchGoogleNearbysResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory FetchGoogleNearbysResponse.fromJson(Map<String, dynamic> json) =>
      _$FetchGoogleNearbysResponseFromJson(json);
}

/// 구글 플레이스 API를 통해 가져온 근처 장소의 리뷰 정보를 담는 응답 모델입니다.
///
/// 리뷰의 고유 번호, 평점, 텍스트 내용, 작성자 정보 및 게시 시간을 포함합니다.
@freezed
abstract class FetchGoogleNearbysReviewsResponse
    with _$FetchGoogleNearbysReviewsResponse {
  /// `FetchGoogleNearbysReviewsResponse`의 팩토리 생성자입니다.
  factory FetchGoogleNearbysReviewsResponse({
    /// 리뷰의 고유 번호
    required int reviewNo,

    /// 평점
    required double rating,

    /// 리뷰 텍스트 내용
    String? text,

    /// 리뷰 작성자 이름
    required String author,

    /// 리뷰 작성자 프로필 이미지 URL
    String? authorImageUrl,

    /// 리뷰 게시 시간
    required DateTime publishTime,
  }) = _FetchGoogleNearbysReviewsResponse;

  /// JSON 맵으로부터 `FetchGoogleNearbysReviewsResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory FetchGoogleNearbysReviewsResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$FetchGoogleNearbysReviewsResponseFromJson(json);
}

// ========== Item 모델들 ==========

/// 예약 가능한 상세 시간대 정보를 담는 모델입니다.
///
/// 특정 예약 섹션 내에서 운영 시간, 최대 수용 인원, 예약 가능 여부 등을 나타냅니다.
@freezed
abstract class TimeSlot with _$TimeSlot {
  /// `TimeSlot`의 팩토리 생성자입니다.
  const factory TimeSlot({
    /// 운영 시간 (예: "10:00 - 12:00")
    required String operatingTime,

    /// 최대 수용 인원
    required String maxCapacity,

    /// 해당 시간대에 예약 가능 여부
    required bool canReservation,
  }) = _TimeSlot;

  /// JSON 맵으로부터 `TimeSlot` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory TimeSlot.fromJson(Map<String, dynamic> json) =>
      _$TimeSlotFromJson(json);
}
