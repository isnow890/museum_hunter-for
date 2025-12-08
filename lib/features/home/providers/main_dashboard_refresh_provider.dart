import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'dashboard_recommendation_provider.dart';
import 'writings_provider.dart';
import 'famous_places_provider.dart';
import '../../mypage/providers/child_profile_provider.dart';
import '../../places/providers/place_providers.dart';
import 'child_library_provider.dart';
import '../../tourism/providers/nearby_festival_provider.dart';
import '../../tourism/providers/nearby_attraction_provider.dart';
import '../../common/providers/weather_provider.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../finder/providers/selected_region_notifier_provider.dart';

part 'main_dashboard_refresh_provider.g.dart';

@riverpod
class MainDashboardRefresh extends _$MainDashboardRefresh {
  @override
  FutureOr<void> build() async {
    ref.listen(childProfileNotifierProvider, (previous, next) {
      if (previous != next) {
        // microtask로 지연하여 프레임이 완전히 끝난 후 invalidate 수행
        Future.microtask(() {
          ref.invalidate(dashboardRecommendationProvider);
          ref.invalidate(childLibraryProvider);
          ref.invalidate(famousPlacesProvider);
          ref.invalidate(placesListNotifierProvider);
        });
      }
    });
    return;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      // 선택된 지역 정보 사용 (GPS 또는 수동 선택)
      final regionState = ref.read(selectedRegionNotifierProvider).valueOrNull;
      final locationState = ref.read(myLocationNotifierProvider).valueOrNull;

      // 선택된 지역의 좌표 사용, null이면 GPS 좌표로 폴백
      final rawLatitude = regionState?.latitude ?? locationState?.position.latitude;
      final rawLongitude = regionState?.longitude ?? locationState?.position.longitude;

      // 소수점 4자리로 반올림하여 미세한 GPS 변화로 인한 불필요한 API 호출 방지
      final latitude = rawLatitude != null ? double.parse(rawLatitude.toStringAsFixed(4)) : null;
      final longitude = rawLongitude != null ? double.parse(rawLongitude.toStringAsFixed(4)) : null;

      // 1. 먼저 invalidate 수행
      if (latitude != null && longitude != null) {
        ref.invalidate(
          currentWeatherProvider(
            latitude: latitude,
            longitude: longitude,
          ),
        );
      } else {
        ref.invalidate(currentWeatherProvider);
      }
      ref.invalidate(writingsProvider(writingType: 'dashboard'));
      ref.invalidate(famousPlacesProvider);
      ref.invalidate(dashboardRecommendationProvider);
      ref.invalidate(childLibraryProvider);
      ref.invalidate(nearbyFestivalProvider);
      ref.invalidate(nearbyAttractionProvider);

      // 2. 실제로 주요 데이터가 로드될 때까지 기다림
      await Future.wait([
        if (latitude != null && longitude != null)
          ref.read(
            currentWeatherProvider(
              latitude: latitude,
              longitude: longitude,
            ).future,
          )
        else
          Future.value(),
        ref.read(writingsProvider(writingType: 'dashboard').future),
        ref.read(dashboardRecommendationProvider.future),
        ref.read(childLibraryProvider.future),
        ref.read(nearbyFestivalProvider.future),
        ref.read(nearbyAttractionProvider.future),
      ]);
    });

    // state가 에러면 다시 throw하여 RefreshIndicator가 에러를 인식하도록 함
    if (state.hasError) {
      throw state.error!;
    }
  }
}
