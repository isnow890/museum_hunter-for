import 'enums.dart';

/// 주변 관광 데이터를 UI에서 쉽게 다루기 위한 뷰 모델.
class TourismNearbyViewData {
  const TourismNearbyViewData({
    required this.contentId,
    required this.contentTypeId,
    required this.title,
    required this.address,
    required this.distanceKm,
    this.thumbnailUrl,
    this.eventStartDate,
    this.eventEndDate,
    required this.isFestival,
    this.mainCategory,
    this.subCategories = const <TourSubCategory>[],
    this.summary,
    this.openingHours,
    this.priceInfo,
    this.contact,
    this.homepage,
    this.requiresReservation = false,
    this.courseInfo,
    this.latitude,
    this.longitude,
    this.copyrightCode,
  });

  final String contentId;
  final String contentTypeId;
  final String title;
  final String address;
  final double distanceKm;
  final String? thumbnailUrl;
  final DateTime? eventStartDate;
  final DateTime? eventEndDate;
  final bool isFestival;
  final TourMainCategory? mainCategory;
  final List<TourSubCategory> subCategories;
  final String? summary;
  final TourOpeningHours? openingHours;
  final String? priceInfo;
  final String? contact;
  final String? homepage;
  final bool requiresReservation;
  final String? courseInfo;
  final double? latitude;
  final double? longitude;
  final String? copyrightCode;
}

/// 운영 시간 정보.
class TourOpeningHours {
  const TourOpeningHours({
    this.weekday,
    this.weekend,
    this.holiday,
    this.extra,
  });

  final String? weekday;
  final String? weekend;
  final String? holiday;
  final String? extra;

  bool get hasData =>
      (weekday?.isNotEmpty ?? false) ||
      (weekend?.isNotEmpty ?? false) ||
      (holiday?.isNotEmpty ?? false) ||
      (extra?.isNotEmpty ?? false);
}
