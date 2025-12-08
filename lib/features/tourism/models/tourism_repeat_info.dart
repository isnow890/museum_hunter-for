import 'package:freezed_annotation/freezed_annotation.dart';

part 'tourism_repeat_info.freezed.dart';
part 'tourism_repeat_info.g.dart';

/// 관광정보 반복/상세 조회 응답.
@freezed
abstract class TourismRepeatInfoResponse with _$TourismRepeatInfoResponse {
  const factory TourismRepeatInfoResponse({
    /// 반복 정보 아이템 목록.
    List<TourismRepeatInfoItem>? items,

    /// 전체 결과 수.
    int? totalCount,

    /// 현재 페이지 번호.
    int? pageNo,

    /// 페이지당 결과 수.
    int? numOfRows,
  }) = _TourismRepeatInfoResponse;

  factory TourismRepeatInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$TourismRepeatInfoResponseFromJson(json);
}

/// 관광정보 반복/상세 아이템.
@freezed
abstract class TourismRepeatInfoItem with _$TourismRepeatInfoItem {
  const factory TourismRepeatInfoItem({
    /// 콘텐츠 ID.
    String? contentid,

    /// 관광타입 ID.
    String? contenttypeid,

    /// 구분 코드(여행코스 등).
    String? fldgubun,

    /// 세부 정보명.
    String? infoname,

    /// 세부 설명.
    String? infotext,

    /// 반복 일련번호.
    String? serialnum,

    /// 하위 콘텐츠 ID.
    String? subcontentid,

    /// 이미지 설명.
    String? subdetailalt,

    /// 이미지 URL.
    String? subdetailimg,

    /// 코스 개요.
    String? subdetailoverview,

    /// 코스명.
    String? subname,

    /// 코스 순번.
    String? subnum,

    /// 객실 코드.
    String? roomcode,

    /// 객실명.
    String? roomtitle,

    /// 객실 규모(평형 등).
    String? roomsize1,

    /// 객실 수.
    String? roomcount,

    /// 객실 기본 수용 인원.
    String? roombasecount,

    /// 객실 최대 수용 인원.
    String? roommaxcount,

    /// 객실 비수기 최소 요금1.
    String? roomoffseasonminfee1,

    /// 객실 비수기 최소 요금2.
    String? roomoffseasonminfee2,

    /// 객실 성수기 최소 요금1.
    String? roompeakseasonminfee1,

    /// 객실 성수기 최소 요금2.
    String? roompeakseasonminfee2,

    /// 객실 소개.
    String? roomintro,

    /// 객실 욕실 시설 여부.
    String? roombathfacility,

    /// 객실 욕실 구비 여부.
    String? roombath,

    /// 홈시어터 보유 여부.
    String? roomhometheater,

    /// 에어컨 구비 여부.
    String? roomaircondition,

    /// TV 구비 여부.
    String? roomtv,

    /// PC 구비 여부.
    String? roompc,

    /// 유선방송 구비 여부.
    String? roomcable,

    /// 인터넷 제공 여부.
    String? roominternet,

    /// 냉장고 구비 여부.
    String? roomrefrigerator,

    /// 세면도구 구비 여부.
    String? roomtoiletries,

    /// 소파 구비 여부.
    String? roomsofa,

    /// 취사 가능 여부.
    String? roomcook,

    /// 테이블 구비 여부.
    String? roomtable,

    /// 헤어드라이어 구비 여부.
    String? roomhairdryer,

    /// 객실 면적(㎡ 등) 추가 정보.
    String? roomsize2,

    /// 객실 이미지1.
    String? roomimg1,

    /// 객실 이미지2.
    String? roomimg2,

    /// 객실 이미지3.
    String? roomimg3,

    /// 객실 이미지4.
    String? roomimg4,

    /// 객실 이미지5.
    String? roomimg5,

    /// 객실 이미지1 저작권 코드.
    String? cpyrhtDivCd1,

    /// 객실 이미지2 저작권 코드.
    String? cpyrhtDivCd2,

    /// 객실 이미지3 저작권 코드.
    String? cpyrhtDivCd3,

    /// 객실 이미지4 저작권 코드.
    String? cpyrhtDivCd4,

    /// 객실 이미지5 저작권 코드.
    String? cpyrhtDivCd5,
  }) = _TourismRepeatInfoItem;

  factory TourismRepeatInfoItem.fromJson(Map<String, dynamic> json) =>
      _$TourismRepeatInfoItemFromJson(json);
}
