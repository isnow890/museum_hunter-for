import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/services/location/my_location_notifier_provider.dart';
import '../../../../finder/providers/region_change_notifier_provider.dart';
import '../../../models/search_option_model.dart';
import '../../../providers/search_option_notifier_provider.dart';
import '../../../providers/selected_date_provider.dart';

/// build 내부에서 호출하여 리스너를 등록합니다(자동 해제).
void attachMuseumListListeners(WidgetRef ref, void Function() onRefresh) {
  // 날짜 변경
  ref.listen<DateTime>(selectedReservationDateProvider, (previous, next) {
    if (previous != next) onRefresh();
  });

  // 검색 옵션 변경
  ref.listen<AsyncValue<SearchOptionModel>>(searchOptionNotifierProvider, (
    previous,
    next,
  ) {
    if (previous != null && previous.hasValue && next.hasValue) {
      final prevOption = previous.value;
      final nextOption = next.value;
      if (_searchOptionsChanged(prevOption, nextOption)) {
        onRefresh();
      }
    }
  });

  // 지역 변경 완료 알림
  ref.listen(regionChangeProvider, (previous, current) {
    if (current != null) onRefresh();
  });

  // 위치 변화 (의미 있는 이동/구군/준비상태)
  ref.listen<AsyncValue<MyLocationState>>(myLocationNotifierProvider, (
    previous,
    next,
  ) {
    if (previous != null && previous.hasValue && next.hasValue) {
      final prevLoc = previous.value!;
      final nextLoc = next.value!;
      final readinessChanged =
          prevLoc.isLocationReady != nextLoc.isLocationReady;
      final districtChanged =
          prevLoc.currentDistrictNo != nextLoc.currentDistrictNo;
      const thresholdDeg = 0.001; // ~111m 근사
      final latDiff = (prevLoc.position.latitude - nextLoc.position.latitude)
          .abs();
      final lngDiff = (prevLoc.position.longitude - nextLoc.position.longitude)
          .abs();
      final movedSignificantly =
          latDiff > thresholdDeg || lngDiff > thresholdDeg;
      if (readinessChanged || districtChanged || movedSignificantly) {
        onRefresh();
      }
    }
  });
}

bool _searchOptionsChanged(SearchOptionModel? prev, SearchOptionModel? next) {
  return prev?.showOnlyAvailable != next?.showOnlyAvailable ||
      prev?.showOnlyFree != next?.showOnlyFree ||
      prev?.showOnlyFavorite != next?.showOnlyFavorite ||
      prev?.excludeVisited != next?.excludeVisited ||
      prev?.sortOrder != next?.sortOrder ||
      prev?.reservationFilter != next?.reservationFilter;
}
