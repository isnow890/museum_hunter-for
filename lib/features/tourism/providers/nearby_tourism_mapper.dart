import 'dart:collection';
import 'dart:math';

import '../models/enums.dart';
import '../models/tourism_nearby.dart';
import '../models/tourism_nearby_view_data.dart';

DateTime? parseTourismDate(String? raw) {
  if (raw == null || raw.length < 8) {
    return null;
  }

  final year = int.tryParse(raw.substring(0, 4));
  final month = int.tryParse(raw.substring(4, 6));
  final day = int.tryParse(raw.substring(6, 8));

  if (year == null || month == null || day == null) {
    return null;
  }

  return DateTime(year, month, day);
}

double? parseDistanceKm(String? rawMeters) {
  final meters = double.tryParse(rawMeters ?? '');
  if (meters == null) {
    return null;
  }
  return meters / 1000;
}

String buildTourismAddress(TourismItem item) {
  final segments = [item.addr1, item.addr2]
      .where((segment) => (segment?.trim().isNotEmpty ?? false))
      .map((segment) => segment!.trim())
      .toList();

  if (segments.isEmpty) {
    return '주소 정보 없음';
  }

  return segments.join(' ');
}

String? parseTourismTime(String? raw) {
  if (raw == null || raw.length < 4) {
    return null;
  }
  final hour = raw.substring(0, 2);
  final minute = raw.substring(2, 4);
  final parsedHour = int.tryParse(hour);
  final parsedMinute = int.tryParse(minute);
  if (parsedHour == null || parsedMinute == null) {
    return null;
  }
  return '${hour.padLeft(2, '0')}:${minute.padLeft(2, '0')}';
}

TourOpeningHours? buildOpeningHoursForItem(
  TourismItem item, {
  required bool isFestival,
}) {
  if (!isFestival) {
    return null;
  }
  final startTime = parseTourismTime(item.eventStartTime);
  final endTime = parseTourismTime(item.eventEndTime);

  if (startTime == null && endTime == null) {
    return null;
  }

  final range = [
    if (startTime != null) startTime,
    if (endTime != null) endTime,
  ].join(' ~ ');

  return TourOpeningHours(extra: range);
}

double? parseCoordinate(String? raw) {
  if (raw == null || raw.isEmpty) {
    return null;
  }
  return double.tryParse(raw);
}

double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
  const earthRadiusKm = 6371.0;
  final dLat = _toRadians(lat2 - lat1);
  final dLon = _toRadians(lon2 - lon1);
  final a =
      (sin(dLat / 2) * sin(dLat / 2)) +
      cos(_toRadians(lat1)) *
          cos(_toRadians(lat2)) *
          (sin(dLon / 2) * sin(dLon / 2));
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return earthRadiusKm * c;
}

double _toRadians(double degree) => degree * (pi / 180.0);

List<TourismNearbyViewData> mapTourismItems(
  Iterable<TourismItem> items, {
  required bool isFestival,
  double? originLatitude,
  double? originLongitude,
}) {
  final results = <TourismNearbyViewData>[];
  final dedup = HashSet<String>();

  for (final item in items) {
    final contentId = item.contentId;
    if (contentId == null || contentId.isEmpty || !dedup.add(contentId)) {
      continue;
    }

    var distanceKm = parseDistanceKm(item.dist) ?? 0;
    final itemLat = parseCoordinate(item.mapY);
    final itemLng = parseCoordinate(item.mapX);
    if (originLatitude != null &&
        originLongitude != null &&
        itemLat != null &&
        itemLng != null) {
      distanceKm = _haversineKm(
        originLatitude,
        originLongitude,
        itemLat,
        itemLng,
      );
    }
    final mainCategory =
        TourMainCategory.fromCat1(item.cat1) ??
        TourMainCategory.fromContentType(item.contentTypeId);
    final subCategories = TourSubCategory.listFromCatCodes(
      cat1: item.cat1,
      cat2: item.cat2,
      cat3: item.cat3,
    );
    final viewData = TourismNearbyViewData(
      contentId: contentId,
      contentTypeId: item.contentTypeId ?? '',
      title: item.title?.trim().isNotEmpty == true
          ? item.title!.trim()
          : '이름 미정',
      address: buildTourismAddress(item),
      distanceKm: distanceKm,
      thumbnailUrl: item.firstImage?.isNotEmpty == true
          ? item.firstImage
          : (item.firstImage?.isNotEmpty == true ? item.firstImage : null),
      eventStartDate: isFestival ? parseTourismDate(item.eventStartDate) : null,
      eventEndDate: isFestival ? parseTourismDate(item.eventEndDate) : null,
      isFestival: isFestival,
      mainCategory: mainCategory,
      subCategories: subCategories,
      openingHours: buildOpeningHoursForItem(item, isFestival: isFestival),
      contact: item.tel,
      requiresReservation: false,
      latitude: itemLat,
      longitude: itemLng,
      copyrightCode: item.cpyrhtDivCd,
    );

    results.add(viewData);
  }

  return results;
}
