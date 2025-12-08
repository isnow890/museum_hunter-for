import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../places/models/places.dart';

part 'selected_place_provider.g.dart';

/// 선택된 장소 상태 클래스
class SelectedPlaceState {
  final FetchPlacesResponse? selectedPlace;
  final DateTime? selectedAt;

  const SelectedPlaceState({
    this.selectedPlace,
    this.selectedAt,
  });

  SelectedPlaceState copyWith({
    FetchPlacesResponse? selectedPlace,
    DateTime? selectedAt,
  }) {
    return SelectedPlaceState(
      selectedPlace: selectedPlace,
      selectedAt: selectedAt ?? this.selectedAt,
    );
  }

  SelectedPlaceState clearSelection() {
    return const SelectedPlaceState(
      selectedPlace: null,
      selectedAt: null,
    );
  }
}

/// 선택된 장소 프로바이더
@riverpod
class SelectedPlace extends _$SelectedPlace {
  @override
  SelectedPlaceState build() {
    return const SelectedPlaceState();
  }

  /// 장소 선택
  void selectPlace(FetchPlacesResponse place) {
    state = SelectedPlaceState(
      selectedPlace: place,
      selectedAt: DateTime.now(),
    );
    print('[SelectedPlace] 장소 선택됨: ${place.placeName} (위도: ${place.latitude}, 경도: ${place.longitude})');
  }

  /// 선택 해제
  void clearSelection() {
    state = state.clearSelection();
    print('[SelectedPlace] 장소 선택 해제됨');
  }
}