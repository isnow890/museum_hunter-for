import 'package:freezed_annotation/freezed_annotation.dart';
import '../../details/models/details.dart';
import 'place_ai_analysis_for_recommendation.dart';
import '../../mypage/models/recommendation_scores.dart';

part 'places.freezed.dart';
part 'places.g.dart';

// ========== Entity 모델들 ==========

/// 장소의 기본 정보를 담는 엔티티 모델입니다.
///
/// 데이터베이스의 장소 테이블과 직접적으로 매핑될 수 있는 핵심 필드들을 포함합니다.
@freezed
abstract class Place with _$Place {
  /// `Place` 엔티티의 팩토리 생성자입니다.
  factory Place({
    /// 장소의 고유 번호
    required int placeNo,

    /// 생성 일시
    required DateTime createdAt,

    /// 마지막 업데이트 일시
    required DateTime updatedAt,

    /// 장소 이름
    required String placeName,

    /// 지역 번호
    required int regionNo,

    /// 장소 타입 (예: 박물관, 미술관 등)
    required int placeType,

    /// 장소 주소
    required String address,

    /// 예약 필요 여부
    required bool isReservationRequired,

    /// 무료 입장 여부 (예: 'Y', 'N')
    required String isForFree,

    /// 공식 웹사이트 URL
    required String siteUrl,

    /// 관람 가이드 URL
    String? viewingGuideUrl,

    /// 예약 페이지 URL
    String? reservationUrl,

    /// 위도
    required double latitude,

    /// 경도
    required double longitude,

    /// 조회수
    required int readCount,

    /// 유효성 여부
    required bool isValid,

    /// 대표 이미지 URL
    String? imageUrl,

    /// 평점
    String? rating,

    /// 리뷰 개수
    int? reviewCount,

    /// 경고 문구
    String? warningText,

    /// 전화번호
    required String telNo,

    /// 관람 오시는 길 URL
    String? viewingComeToUrl,

    /// 실시간 예약 정보 제공 여부
    bool? isRealtimeBookingInfo,
  }) = _Place;

  /// JSON 맵으로부터 `Place` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory Place.fromJson(Map<String, dynamic> json) => _$PlaceFromJson(json);
}

// ========== Response 모델들 ==========

/// 장소 상세 조회 API 응답을 위한 모델입니다.
///
/// `Place` 엔티티의 기본 정보 외에 사용자별 맞춤 정보(예: 즐겨찾기 여부, 방문 여부) 및
/// 추가적인 상세 정보(예: 이미지 URL 목록, 예약 데이터, 리뷰)를 포함합니다.
@freezed
abstract class FetchPlacesResponse with _$FetchPlacesResponse {
  /// `FetchPlacesResponse`의 팩토리 생성자입니다.
  const factory FetchPlacesResponse({
    /// 장소의 고유 번호
    required int placeNo,

    /// 장소 이름
    required String placeName,

    /// 지역 번호
    required int regionNo,

    /// 지역 이름
    required String regionName,

    /// 장소 타입
    required int placeType,

    /// 짧은 주소
    required String shortAddress,

    /// 전체 주소
    required String address,

    /// 예약 필요 여부
    required bool isReservationRequired,

    /// 무료 입장 여부
    required String isForFree,

    /// 공식 웹사이트 URL
    required String? siteUrl,

    /// 관람 가이드 URL
    required String? viewingGuideUrl,

    /// 관람 오시는 길 URL
    required String? viewingComeToUrl,

    /// 예약 페이지 URL
    required String? reservationUrl,

    /// 위도
    required double latitude,

    /// 경도
    required double longitude,

    /// 조회수
    required int readCount,

    /// 대표 이미지 URL
    required String? imageUrl,

    /// 평점
    required String? rating,

    /// 리뷰 개수
    required int? reviewCount,

    /// 경고 문구
    required String? warningText,

    /// 전화번호
    required String? telNo,

    /// 마지막 업데이트 일시
    required DateTime? updatedAt,

    /// 사용자의 즐겨찾기 여부
    required bool isFavorite,

    /// 예약 가능 여부
    required bool? canReservation,

    /// 현재 위치로부터의 거리
    required double? distance,

    /// 장소의 모든 이미지 URL 목록
    required List<String>? imageUrls,

    /// 예약 관련 데이터 섹션 목록
    required List<ReservationSection>? reservationData,

    /// 구글 장소 리뷰 목록
    required List<GooglePlaceReviewItem>? reviews,

    /// 즐겨찾기 수
    required int favoriteCount,

    /// 사용자의 방문 여부
    required bool isVisited,

    /// 추천 점수 정보 (API 제공 시)
    RecommendationScores? recommendationScores,

    /// AI 분석 데이터 (추천 계산용)
    PlaceAiAnalysisForRecommendation? aiAnalysis,

    /// 도서관 코드 (프론트엔드 전용, 도서관 마커에만 사용)
    @JsonKey(includeFromJson: false, includeToJson: false)
    String? libraryCode,
  }) = _FetchPlacesResponse;

  /// JSON 맵으로부터 `FetchPlacesResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory FetchPlacesResponse.fromJson(Map<String, dynamic> json) =>
      _$FetchPlacesResponseFromJson(json);
}

/// 페이지네이션된 장소 목록 응답을 위한 모델입니다.
///
/// 장소 목록과 함께 페이지네이션 관련 메타 정보([PaginationMeta])를 포함합니다.
@freezed
abstract class PaginatedPlacesResponse with _$PaginatedPlacesResponse {
  /// `PaginatedPlacesResponse`의 팩토리 생성자입니다.
  const factory PaginatedPlacesResponse({
    /// 장소 목록 (기본값은 빈 리스트)
    @Default([]) List<FetchPlacesResponse> places,

    /// 페이지네이션 메타 정보
    required PaginationMeta meta,
  }) = _PaginatedPlacesResponse;

  /// JSON 맵으로부터 `PaginatedPlacesResponse` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory PaginatedPlacesResponse.fromJson(Map<String, dynamic> json) =>
      _$PaginatedPlacesResponseFromJson(json);
}

// ========== Item 모델들 ==========

/// 페이지네이션 관련 메타 정보를 담는 모델입니다.
///
/// 현재 페이지, 총 페이지 수, 총 항목 수, 다음 페이지 존재 여부 등을 나타냅니다.
@freezed
abstract class PaginationMeta with _$PaginationMeta {
  /// `PaginationMeta`의 팩토리 생성자입니다.
  const factory PaginationMeta({
    /// 현재 페이지 번호
    required int currentPage,

    /// 전체 페이지 수
    required int totalPages,

    /// 전체 항목(장소) 수
    required int totalCount,

    /// 다음 페이지 존재 여부
    required bool hasNextPage,
  }) = _PaginationMeta;

  /// JSON 맵으로부터 `PaginationMeta` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory PaginationMeta.fromJson(Map<String, dynamic> json) =>
      _$PaginationMetaFromJson(json);
}

/// 예약 섹션 정보를 담는 모델입니다.
///
/// 하나의 장소 내에서 여러 예약 카테고리(예: 상설 전시, 특별 전시)를 나타낼 수 있습니다.
@freezed
abstract class ReservationSection with _$ReservationSection {
  /// `ReservationSection`의 팩토리 생성자입니다.
  const factory ReservationSection({
    /// 예약 섹션의 고유 시퀀스 번호
    required int seq,

    /// 예약 섹션의 이름
    required String sectionName,

    /// 해당 섹션의 예약 가능 여부
    required bool canReservation,

    /// 예약 상세 정보 목록
    required List<ReservationDetail>? details,

    /// 알림 설정 가능 여부
    required bool isNotificationEnabled,

    /// 예약 페이지 URL
    required String reservationUrl,
  }) = _ReservationSection;

  /// JSON 맵으로부터 `ReservationSection` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory ReservationSection.fromJson(Map<String, dynamic> json) =>
      _$ReservationSectionFromJson(json);
}

/// 예약 상세 정보를 담는 모델입니다.
///
/// 특정 날짜에 대한 예약 가능 여부 및 시간대별 예약 정보([TimeSlotItem])를 포함합니다.
@freezed
abstract class ReservationDetail with _$ReservationDetail {
  /// `ReservationDetail`의 팩토리 생성자입니다.
  const factory ReservationDetail({
    /// 예약 날짜 (YYYY-MM-DD 형식의 문자열)
    required String date,

    /// 해당 날짜에 예약 가능 여부
    required bool canReservation,

    /// 시간대별 예약 정보 목록
    required List<TimeSlotItem> items,
  }) = _ReservationDetail;

  /// JSON 맵으로부터 `ReservationDetail` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory ReservationDetail.fromJson(Map<String, dynamic> json) =>
      _$ReservationDetailFromJson(json);
}

/// 시간대별 예약 정보를 담는 모델입니다.
///
/// 운영 시간, 최대 수용 인원, 해당 시간대의 예약 가능 여부 등을 나타냅니다.
@freezed
abstract class TimeSlotItem with _$TimeSlotItem {
  /// `TimeSlotItem`의 팩토리 생성자입니다.
  const factory TimeSlotItem({
    /// 운영 시간 (예: "10:00 - 12:00")
    required String operatingTime,

    /// 최대 수용 인원
    required String maxCapacity,

    /// 해당 시간대에 예약 가능 여부
    required bool canReservation,
  }) = _TimeSlotItem;

  /// JSON 맵으로부터 `TimeSlotItem` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory TimeSlotItem.fromJson(Map<String, dynamic> json) =>
      _$TimeSlotItemFromJson(json);
}

/// 구글 장소 리뷰 정보를 담는 모델입니다.
///
/// 리뷰 작성자의 정보, 평점, 리뷰 텍스트, 게시 시간 등을 포함합니다.
@freezed
abstract class GooglePlaceReviewItem with _$GooglePlaceReviewItem {
  /// `GooglePlaceReviewItem`의 팩토리 생성자입니다.
  const factory GooglePlaceReviewItem({
    /// 작성자 프로필 사진 URL
    required String photoUri,

    /// 작성자 표시 이름
    required String displayName,

    /// 평점
    double? rating,

    /// 리뷰 텍스트 내용
    String? text,

    /// 리뷰 게시 시간
    required DateTime publishTime,
  }) = _GooglePlaceReviewItem;

  /// `FetchGoogleNearbysReviewsResponse`로부터 `GooglePlaceReviewItem` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory GooglePlaceReviewItem.fromNearbyReview(
    FetchGoogleNearbysReviewsResponse review,
  ) {
    return GooglePlaceReviewItem(
      photoUri: review.authorImageUrl ?? '',
      displayName: review.author,
      rating: review.rating,
      text: review.text,
      publishTime: review.publishTime,
    );
  }

  /// JSON 맵으로부터 `GooglePlaceReviewItem` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory GooglePlaceReviewItem.fromJson(Map<String, dynamic> json) =>
      _$GooglePlaceReviewItemFromJson(json);
}
