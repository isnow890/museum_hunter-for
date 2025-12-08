import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/location_constants.dart';
import '../../../core/exceptions/app_exception.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../models/enums.dart';
import '../models/tourism_nearby_view_data.dart';
import 'nearby_tourism_fetch.dart';

part 'nearby_category_provider.g.dart';

const _radiusMeters = 15000;
const _numOfRows = 10;

@Riverpod(keepAlive: true)
Future<List<TourismNearbyViewData>> nearbyTourismCategory(
  Ref ref,
  TourMainCategory category,
) async {
  Future<List<TourismNearbyViewData>> fetch({
    required double latitude,
    required double longitude,
  }) async {
    return fetchNearbyTourism(
      ref: ref,
      latitude: latitude,
      longitude: longitude,
      radius: _radiusMeters,
      numOfRows: _numOfRows,
      category: category,
    );
  }

  try {
    // ref.watch로 의존성 선언 - 값이 변경되면 자동으로 재빌드
    final locationState = await ref.watch(myLocationNotifierProvider.future);
    return await fetch(
      latitude: locationState.position.latitude,
      longitude: locationState.position.longitude,
    );
  } catch (error, stackTrace) {
    if (error is AppException) {
      Error.throwWithStackTrace(error, stackTrace);
    }
    return fetch(
      latitude: LocationConstants.defaultLocation.latitude,
      longitude: LocationConstants.defaultLocation.longitude,
    );
  }
}
