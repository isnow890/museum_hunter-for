import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../places/models/places.dart';
import '../../places/providers/place_providers.dart';
import '../../finder/screens/widgets/dialogs/overlapping_places_dialog.dart';
// no-op

/// 겹치는 마커 처리를 담당하는 서비스 (간소화 버전)
class OverlappingMarkerService {
  final WidgetRef ref;
  final BuildContext context;

  OverlappingMarkerService({required this.ref, required this.context});

  /// 겹치는 장소들 분석: 좌표를 기준으로 그룹화 (간단화)
  Map<String, List<FetchPlacesResponse>> analyzeOverlappingPlaces(
    List<FetchPlacesResponse> places,
  ) {
    final Map<String, List<FetchPlacesResponse>> groups = {};
    for (final place in places) {
      final key =
          '${place.latitude.toStringAsFixed(6)}_${place.longitude.toStringAsFixed(6)}';
      groups.putIfAbsent(key, () => []).add(place);
    }
    return groups;
  }

  /// 대표 장소 선택 로직 (간단화: 동일 좌표면 첫 번째)
  FetchPlacesResponse? getRepresentativePlace(double lat, double lng) {
    final places = ref.read(globalPlacesNotifierProvider).valueOrNull ?? [];
    for (final p in places) {
      if (p.latitude == lat && p.longitude == lng) return p;
    }
    return null;
  }

  /// 단일 장소 탭 처리
  void handleSinglePlaceTap(FetchPlacesResponse place) {
    // 향후 상세 페이지 이동 등 처리 가능
  }

  /// 겹치는 좌표 마커 탭 처리 (간단화)
  void handleMarkerTap(double lat, double lng) {
    // 같은 좌표의 장소들 모아 다이얼로그로 표시
    final places = ref.read(globalPlacesNotifierProvider).valueOrNull ?? [];
    final key = '${lat.toStringAsFixed(6)}_${lng.toStringAsFixed(6)}';
    final groups = analyzeOverlappingPlaces(places);
    final list = groups[key] ?? [];
    if (list.isEmpty) return;
    showOverlappingPlacesDialog(context, list);
  }

  /// 같은 좌표에 여러 장소가 있는지 여부
  bool hasOverlappingPlaces(double lat, double lng) {
    final places = ref.read(globalPlacesNotifierProvider).valueOrNull ?? [];
    final key = '${lat.toStringAsFixed(6)}_${lng.toStringAsFixed(6)}';
    final groups = analyzeOverlappingPlaces(places);
    final list = groups[key] ?? const <FetchPlacesResponse>[];
    return list.length > 1;
  }

  /// 선택 다이얼로그 표시
  void showPlaceSelectionDialog(
    BuildContext ctx,
    List<FetchPlacesResponse> places,
    double centerLat,
    double centerLng,
  ) {
    if (places.isEmpty) return;
    showOverlappingPlacesDialog(ctx, places);
  }
}
