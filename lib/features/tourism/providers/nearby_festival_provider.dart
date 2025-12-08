import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod/riverpod.dart';
import '../../../core/constants/location_constants.dart';
import '../../../core/exceptions/app_exception.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../common/providers/distance_range_provider.dart';
import '../../finder/providers/selected_region_notifier_provider.dart';
import '../models/enums.dart';
import '../models/tourism_nearby_view_data.dart';
import 'nearby_tourism_fetch.dart';

part 'nearby_festival_provider.g.dart';

/// 주변 진행 중인 행사 데이터를 제공합니다.
@Riverpod(keepAlive: true)
Future<List<TourismNearbyViewData>> nearbyFestival(Ref ref) async {
  // 대시보드에서 선택된 거리 범위 감시
  final distanceRange = ref.watch(dashboardDistanceRangeProvider);
  final radiusMeters = distanceRange.meters;

  try {
    // 선택된 지역 정보 사용 (GPS 또는 수동 선택)
    // ref.watch로 의존성 선언 - 값이 변경되면 자동으로 재빌드
    final regionState = await ref.watch(selectedRegionNotifierProvider.future);
    final locationState = await ref.watch(myLocationNotifierProvider.future);

    // 선택된 지역의 좌표 사용, null이면 GPS 좌표로 폴백
    final latitude = regionState.latitude ?? locationState.position.latitude;
    final longitude = regionState.longitude ?? locationState.position.longitude;
    return await fetchNearbyTourism(
      ref: ref,
      latitude: latitude,
      longitude: longitude,
      radius: radiusMeters,
      category: TourMainCategory.festival,
      contentType: TourismContentType.festival,
      treatAsFestival: true,
    );
  } catch (error, stackTrace) {
    if (error is AppException) {
      Error.throwWithStackTrace(error, stackTrace);
    }

    return fetchNearbyTourism(
      ref: ref,
      latitude: LocationConstants.defaultLocation.latitude,
      longitude: LocationConstants.defaultLocation.longitude,
      radius: radiusMeters,
      category: TourMainCategory.festival,
      contentType: TourismContentType.festival,
      treatAsFestival: true,
    );
  }
}
