import 'package:freezed_annotation/freezed_annotation.dart';

part 'tourism_nearby.freezed.dart';
part 'tourism_nearby.g.dart';

/// 주변 관광정보 조회 응답.
@freezed
abstract class NearbyTourismResponse with _$NearbyTourismResponse {
  const factory NearbyTourismResponse({
    /// 관광정보 목록.
    List<TourismItem>? items,

    /// 전체 결과 수.
    int? totalCount,

    /// 현재 페이지 번호 (예시 응답 기준).
    int? pageNo,

    /// 페이지당 결과 수 (예시 응답 기준).
    int? numOfRows,
  }) = _NearbyTourismResponse;

  factory NearbyTourismResponse.fromJson(Map<String, dynamic> json) =>
      _$NearbyTourismResponseFromJson(json);
}

/// 주변 관광정보 아이템.
@freezed
abstract class TourismItem with _$TourismItem {
  const factory TourismItem({
    /// 콘텐츠 ID.
    String? contentId,

    /// 관광타입 ID (12: 관광지 등).
    String? contentTypeId,

    /// 관광지명.
    String? title,

    /// 기본 주소.
    String? addr1,

    /// 상세 주소.
    String? addr2,

    /// 행사 시작일(YYYYMMDD).
    String? eventStartDate,

    /// 행사 종료일(YYYYMMDD).
    String? eventEndDate,

    /// 행사 시작 시간(HHmm).
    String? eventStartTime,

    /// 행사 종료 시간(HHmm).
    String? eventEndTime,

    /// 경도 좌표(WGS84).
    String? mapX,

    /// 위도 좌표(WGS84).
    String? mapY,

    /// 조회 기준점과의 거리 (m).
    String? dist,

    /// 대표 이미지 URL.
    String? firstImage,

    /// 썸네일 이미지 URL.
    String? firstImage2,

    /// 문의 전화.
    String? tel,

    /// 최초 등록일(YYYYMMDDHHMMSS).
    String? createdTime,

    /// 수정일(YYYYMMDDHHMMSS).
    String? modifiedTime,

    /// 시군구 코드.
    String? sigunguCode,

    /// 지역 코드.
    String? areaCode,

    /// 분류 대분류 코드.
    String? cat1,

    /// 분류 중분류 코드.
    String? cat2,

    /// 분류 소분류 코드.
    String? cat3,

    /// 우편번호.
    String? zipCode,

    /// 저작권 구분 코드.
    String? cpyrhtDivCd,

    /// 지도 레벨.
    String? mlevel,

    /// 법정동 시도 코드.
    String? lDongRegnCd,

    /// 법정동 시군구 코드.
    String? lDongSignguCd,

    /// 분류체계 대분류.
    String? lclsSystm1,

    /// 분류체계 중분류.
    String? lclsSystm2,

    /// 분류체계 소분류.
    String? lclsSystm3,
  }) = _TourismItem;

  factory TourismItem.fromJson(Map<String, dynamic> json) =>
      _$TourismItemFromJson(json);
}
