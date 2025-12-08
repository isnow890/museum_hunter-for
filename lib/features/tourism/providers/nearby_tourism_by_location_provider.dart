import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/enums.dart';
import '../models/tourism_nearby_view_data.dart';
import 'nearby_tourism_fetch.dart';

part 'nearby_tourism_by_location_provider.g.dart';

@riverpod
Future<List<TourismNearbyViewData>> nearbyTourismByLocation(
  Ref ref, {
  required double latitude,
  required double longitude,
  required TourMainCategory category,
  int radius = defaultRadiusMeters,
  int numOfRows = defaultNumOfRows,
}) async {
  return fetchNearbyTourism(
    ref: ref,
    latitude: latitude,
    longitude: longitude,
    radius: radius,
    numOfRows: numOfRows,
    category: category,
  );
}
