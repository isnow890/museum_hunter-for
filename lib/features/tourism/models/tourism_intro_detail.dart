import 'package:freezed_annotation/freezed_annotation.dart';

part 'tourism_intro_detail.freezed.dart';
part 'tourism_intro_detail.g.dart';

/// 관광정보 상세 이미지 아이템
@freezed
abstract class TourismImageItem with _$TourismImageItem {
  const factory TourismImageItem({
    /// 콘텐츠 ID
    required String contentId,

    /// 콘텐츠 타입 ID (관광지, 문화시설 등)
    required String contentTypeId,

    /// 이미지 제목
    required String imageTitle,

    /// 원본 이미지 URL
    required String imageUrl,

    /// 썸네일 이미지 URL
    required String thumbnailUrl,
  }) = _TourismImageItem;

  factory TourismImageItem.fromJson(Map<String, dynamic> json) =>
      _$TourismImageItemFromJson(json);
}

/// 관광정보 소개 상세 정보 DTO
@freezed
abstract class TourismIntroDetailDto with _$TourismIntroDetailDto {
  const factory TourismIntroDetailDto({
    /// 콘텐츠 ID (고유 식별자)
    required String contentId,

    /// 콘텐츠 타입 ID (12:관광지, 14:문화시설, 15:축제공연행사, 25:여행코스, 28:레포츠, 32:숙박, 38:쇼핑, 39:음식점)
    required String contentTypeId,

    /// 관광지 상세 정보 (contentTypeId: 12)
    TourismIntroTouristDetailDto? tourist,

    /// 문화시설 상세 정보 (contentTypeId: 14)
    TourismIntroCultureDetailDto? culture,

    /// 축제공연 상세 정보 (contentTypeId: 15)
    TourismIntroFestivalDetailDto? festival,

    /// 레포츠 상세 정보 (contentTypeId: 28)
    TourismIntroLeportsDetailDto? leports,

    /// 음식점 상세 정보 (contentTypeId: 39)
    TourismIntroFoodDetailDto? food,

    /// 쇼핑 상세 정보 (contentTypeId: 38)
    TourismIntroShoppingDetailDto? shopping,

    /// 상세 이미지 목록
    @Default([]) List<TourismImageItem> detailImages,
  }) = _TourismIntroDetailDto;

  factory TourismIntroDetailDto.fromJson(Map<String, dynamic> json) =>
      _$TourismIntroDetailDtoFromJson(json);
}

/// 관광지 소개 상세 정보 (contentTypeId: 12)
@freezed
abstract class TourismIntroTouristDetailDto
    with _$TourismIntroTouristDetailDto {
  const factory TourismIntroTouristDetailDto({
    /// 수용가능인원
    String? accomCount,

    /// 체험가능연령
    String? expAgeRange,

    /// 체험안내
    String? expGuide,

    /// 세계유산유무1
    String? heritage1,

    /// 세계유산유무2
    String? heritage2,

    /// 세계유산유무3
    String? heritage3,

    /// 문의 및 안내
    String? infoCenter,

    /// 개장일
    String? openDate,

    /// 주차장
    String? parking,

    /// 쉬는날
    String? restDate,

    /// 이용계절
    String? useSeason,

    /// 이용시간
    String? useTime,
  }) = _TourismIntroTouristDetailDto;

  factory TourismIntroTouristDetailDto.fromJson(Map<String, dynamic> json) =>
      _$TourismIntroTouristDetailDtoFromJson(json);
}

/// 문화시설 소개 상세 정보 (contentTypeId: 14)
@freezed
abstract class TourismIntroCultureDetailDto
    with _$TourismIntroCultureDetailDto {
  const factory TourismIntroCultureDetailDto({
    /// 수용가능인원
    String? accomCount,

    /// 문의 및 안내
    String? infoCenter,

    /// 주차장
    String? parking,

    /// 주차요금
    String? parkingFee,

    /// 쉬는날
    String? restDate,

    /// 이용요금
    String? useFee,

    /// 이용시간
    String? useTime,

    /// 규모
    String? scale,

    /// 관람소요시간
    String? spendTime,

    /// 할인정보
    String? discountInfo,
  }) = _TourismIntroCultureDetailDto;

  factory TourismIntroCultureDetailDto.fromJson(Map<String, dynamic> json) =>
      _$TourismIntroCultureDetailDtoFromJson(json);
}

/// 축제공연 소개 상세 정보 (contentTypeId: 15)
@freezed
abstract class TourismIntroFestivalDetailDto
    with _$TourismIntroFestivalDetailDto {
  const factory TourismIntroFestivalDetailDto({
    /// 관람가능연령
    String? ageLimit,

    /// 예매처
    String? bookingPlace,

    /// 할인정보
    String? discountInfo,

    /// 행사종료일
    String? eventEndDate,

    /// 행사홈페이지
    String? eventHomepage,

    /// 행사장소
    String? eventPlace,

    /// 행사시작일
    String? eventStartDate,

    /// 장소소개
    String? placeInfo,

    /// 공연시간
    String? playTime,

    /// 프로그램
    String? program,

    /// 관람소요시간
    String? spendTime,

    /// 주최자1
    String? sponsor1,

    /// 주최자1연락처
    String? sponsor1Tel,

    /// 주관사2
    String? sponsor2,

    /// 주관사2연락처
    String? sponsor2Tel,

    /// 부대행사
    String? subEvent,

    /// 이용시간
    String? useTime,
  }) = _TourismIntroFestivalDetailDto;

  factory TourismIntroFestivalDetailDto.fromJson(Map<String, dynamic> json) =>
      _$TourismIntroFestivalDetailDtoFromJson(json);
}

/// 레포츠 소개 상세 정보 (contentTypeId: 28)
@freezed
abstract class TourismIntroLeportsDetailDto
    with _$TourismIntroLeportsDetailDto {
  const factory TourismIntroLeportsDetailDto({
    /// 수용가능인원
    String? accomCount,

    /// 체험가능연령
    String? expAgeRange,

    /// 문의 및 안내
    String? infoCenter,

    /// 개장기간
    String? openPeriod,

    /// 주차요금
    String? parkingFee,

    /// 주차장
    String? parking,

    /// 예약안내
    String? reservation,

    /// 쉬는날
    String? restDate,

    /// 규모
    String? scale,

    /// 이용요금
    String? useFee,

    /// 이용시간
    String? useTime,
  }) = _TourismIntroLeportsDetailDto;

  factory TourismIntroLeportsDetailDto.fromJson(Map<String, dynamic> json) =>
      _$TourismIntroLeportsDetailDtoFromJson(json);
}

/// 음식점 소개 상세 정보 (contentTypeId: 39)
@freezed
abstract class TourismIntroFoodDetailDto with _$TourismIntroFoodDetailDto {
  const factory TourismIntroFoodDetailDto({
    /// 대표메뉴
    String? firstMenu,

    /// 문의 및 안내
    String? infoCenter,

    /// 개업일
    String? openDate,

    /// 영업시간
    String? openTime,

    /// 주차장
    String? parking,

    /// 예약안내
    String? reservation,

    /// 쉬는날
    String? restDate,

    /// 규모
    String? scale,

    /// 좌석수
    String? seat,

    /// 금연/흡연여부
    String? smoking,

    /// 취급메뉴
    String? treatMenu,

    /// 인허가번호
    String? licenseNumber,
  }) = _TourismIntroFoodDetailDto;

  factory TourismIntroFoodDetailDto.fromJson(Map<String, dynamic> json) =>
      _$TourismIntroFoodDetailDtoFromJson(json);
}

/// 쇼핑 소개 상세 정보 (contentTypeId: 38)
@freezed
abstract class TourismIntroShoppingDetailDto
    with _$TourismIntroShoppingDetailDto {
  const factory TourismIntroShoppingDetailDto({
    /// 장터날
    String? fairDay,

    /// 문의 및 안내
    String? infoCenter,

    /// 개업일
    String? openDate,

    /// 영업시간
    String? openTime,

    /// 주차장
    String? parking,

    /// 쉬는날
    String? restDate,

    /// 화장실정보
    String? restroom,

    /// 판매품목
    String? saleItem,

    /// 규모
    String? scale,

    /// 매장안내
    String? shopGuide,
  }) = _TourismIntroShoppingDetailDto;

  factory TourismIntroShoppingDetailDto.fromJson(Map<String, dynamic> json) =>
      _$TourismIntroShoppingDetailDtoFromJson(json);
}
