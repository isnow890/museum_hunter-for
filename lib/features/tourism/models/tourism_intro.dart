import 'package:freezed_annotation/freezed_annotation.dart';

part 'tourism_intro.freezed.dart';
part 'tourism_intro.g.dart';

/// 관광정보 소개정보 조회 응답.
@freezed
abstract class TourismIntroResponse with _$TourismIntroResponse {
  const factory TourismIntroResponse({
    /// 소개정보 아이템 목록.
    List<TourismIntroItem>? items,

    /// 전체 결과 수.
    int? totalCount,
  }) = _TourismIntroResponse;

  factory TourismIntroResponse.fromJson(Map<String, dynamic> json) =>
      _$TourismIntroResponseFromJson(json);
}

/// 관광정보 소개정보 아이템.
@freezed
abstract class TourismIntroItem with _$TourismIntroItem {
  const factory TourismIntroItem({
    /// 콘텐츠 ID.
    String? contentid,

    /// 관광타입 ID.
    String? contenttypeid,

    /// 문의 및 안내 정보.
    String? infocenter,

    /// 주차 정보.
    String? parking,

    /// 휴무일 정보.
    String? restdate,

    /// 이용 시간.
    String? usetime,

    /// 체험 안내.
    String? expguide,

    /// 세계문화유산 여부.
    String? heritage1,

    /// 세계자연유산 여부.
    String? heritage2,

    /// 세계기록유산 여부.
    String? heritage3,

    /// 수용 인원.
    String? accomcount,

    /// 유모차 대여 가능 여부.
    String? chkbabycarriage,

    /// 신용카드 사용 가능 여부.
    String? chkcreditcard,

    /// 반려동물 동반 가능 여부.
    String? chkpet,

    /// 체험 가능 연령.
    String? expagerange,

    /// 문화시설 문의처.
    String? infocenterculture,

    /// 문화시설 주차 정보.
    String? parkingculture,

    /// 문화시설 휴무일.
    String? restdateculture,

    /// 이용 요금.
    String? usefee,

    /// 문화시설 이용 시간.
    String? usetimeculture,

    /// 규모.
    String? scale,

    /// 관람 소요 시간.
    String? spendtime,

    /// 문화시설 수용 인원.
    String? accomcountculture,

    /// 문화시설 유모차 정보.
    String? chkbabycarriageculture,

    /// 문화시설 신용카드 정보.
    String? chkcreditcardculture,

    /// 문화시설 반려동물 정보.
    String? chkpetculture,

    /// 할인 정보.
    String? discountinfo,

    /// 이용 가능 연령 제한.
    String? agelimit,
  }) = _TourismIntroItem;

  factory TourismIntroItem.fromJson(Map<String, dynamic> json) =>
      _$TourismIntroItemFromJson(json);
}
