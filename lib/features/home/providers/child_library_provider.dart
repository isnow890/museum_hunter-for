import 'package:geolocator/geolocator.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/exceptions/app_exception.dart';
import '../../library/providers/library_provider.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../finder/providers/selected_region_notifier_provider.dart';
import '../../places/models/places.dart';
import '../../map/providers/library_markers_provider.dart';

part 'child_library_provider.g.dart';

/// 주변 어린이 도서관 목록을 제공하는 프로바이더.
@Riverpod(keepAlive: true)
Future<List<FetchPlacesResponse>> childLibrary(Ref ref) async {
  try {
    final libraries = await ref.watch(librariesProvider.future);
    if (libraries.isEmpty) {
      return [];
    }

    // 선택된 지역 정보 사용 (GPS 또는 수동 선택)
    // ref.watch로 의존성 선언 - 값이 변경되면 자동으로 재빌드
    final regionState = await ref.watch(selectedRegionNotifierProvider.future);
    final locationState = await ref.watch(myLocationNotifierProvider.future);
    final isLocationReady = locationState.isLocationReady;

    final availableLibraries = libraries
        .where(
          (library) =>
              library.latitude != null && library.longitude != null,
        )
        .map((library) => LibraryMarkerData(library: library))
        .toList();

    if (availableLibraries.isEmpty) {
      return [];
    }

    // 선택된 지역의 좌표 사용, null이면 GPS 좌표로 폴백
    final userLat = regionState.latitude ?? locationState.position.latitude;
    final userLng = regionState.longitude ?? locationState.position.longitude;

    final mapped = availableLibraries.map((library) {
      final distanceKm = isLocationReady
          ? Geolocator.distanceBetween(
                userLat,
                userLng,
                library.latitude,
                library.longitude,
              ) /
              1000
          : null;

      return library.toFetchPlacesResponse(distanceKm: distanceKm);
    }).toList();

    if (isLocationReady) {
      mapped.sort((a, b) {
        final aDistance = a.distance ?? double.infinity;
        final bDistance = b.distance ?? double.infinity;
        return aDistance.compareTo(bDistance);
      });
    } else {
      mapped.sort((a, b) => a.placeName.compareTo(b.placeName));
    }

    return mapped.take(6).toList();
  } catch (error, stackTrace) {
    if (error is AppException) {
      Error.throwWithStackTrace(error, stackTrace);
    }

    throw AppException(
      '어린이 도서관 정보를 불러오지 못했습니다.',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
