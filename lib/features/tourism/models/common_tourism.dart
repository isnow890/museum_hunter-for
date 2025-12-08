import 'package:freezed_annotation/freezed_annotation.dart';

part 'common_tourism.freezed.dart';
part 'common_tourism.g.dart';

/// 관광정보 공통 조회 응답.
@freezed
abstract class CommonTourismResponse with _$CommonTourismResponse {
  const factory CommonTourismResponse({
    /// 공통 정보 아이템 목록.
    List<CommonTourismItem>? items,

    /// 전체 결과 수.
    int? totalCount,
  }) = _CommonTourismResponse;

  factory CommonTourismResponse.fromJson(Map<String, dynamic> json) =>
      _$CommonTourismResponseFromJson(json);
}

/// 관광정보 공통 아이템.
@freezed
abstract class CommonTourismItem with _$CommonTourismItem {
  const factory CommonTourismItem({
    /// 콘텐츠 ID.
    String? contentid,

    /// 관광타입 ID.
    String? contenttypeid,

    /// 최초 등록일(YYYYMMDDHHMMSS).
    String? createdtime,

    /// 홈페이지 URL.
    String? homepage,

    /// 수정일(YYYYMMDDHHMMSS).
    String? modifiedtime,

    /// 대표 전화번호.
    String? tel,

    /// 전화 안내 명칭.
    String? telname,

    /// 관광지명.
    String? title,

    /// 대표 이미지 URL.
    String? firstimage,

    /// 썸네일 이미지 URL.
    String? firstimage2,

    /// 저작권 구분 코드.
    String? cpyrhtDivCd,

    /// 지역 코드.
    String? areacode,

    /// 시군구 코드.
    String? sigungucode,

    /// 분류 대분류 코드.
    String? cat1,

    /// 분류 중분류 코드.
    String? cat2,

    /// 분류 소분류 코드.
    String? cat3,

    /// 기본 주소.
    String? addr1,

    /// 상세 주소.
    String? addr2,

    /// 우편번호.
    String? zipcode,

    /// 경도 좌표(WGS84).
    String? mapx,

    /// 위도 좌표(WGS84).
    String? mapy,

    /// 지도 레벨.
    String? mlevel,

    /// 콘텐츠 개요.
    String? overview,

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
  }) = _CommonTourismItem;

  factory CommonTourismItem.fromJson(Map<String, dynamic> json) =>
      _$CommonTourismItemFromJson(json);
}
