import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/exceptions/app_exception.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../common/providers/distance_range_provider.dart';
import '../../finder/providers/selected_region_notifier_provider.dart';
import '../../curation/services/recommendation_calculation_service.dart';
import '../../auth/providers/global_notifier_provider.dart';
import '../models/dashboard_recommendation.dart';
import '../repositories/dashboard_recommendation_repository.dart';
import '../../mypage/models/child_profile.dart';
import '../../mypage/providers/child_profile_provider.dart';

part 'dashboard_recommendation_provider.g.dart';

/// 위치/로그인 상태를 고려해 맞춤 추천 장소 4개를 반환하는 프로바이더
@Riverpod(keepAlive: true)
Future<DashboardRecommendationResponse> dashboardRecommendation(Ref ref) async {
  final globalUser = ref.watch(globalNotifierProvider);
  if (globalUser == null) {
    return const DashboardRecommendationResponse();
  }

  // 주의: ref.listen 제거 - main_dashboard_refresh_provider에서 이미 처리 중
  // childProfileNotifierProvider 변경 감지는 main_dashboard_refresh_provider에서 수행

  final repository = ref.watch(dashboardRecommendationRepositoryProvider);
  final distanceRange = ref.watch(dashboardDistanceRangeProvider);

  // 선택된 지역 정보 사용 (GPS 또는 수동 선택)
  final regionState = await ref.watch(selectedRegionNotifierProvider.future);
  final locationState = await ref.watch(myLocationNotifierProvider.future);

  final children = ref.watch(childProfileNotifierProvider);

  // 선택된 지역의 좌표 사용, null이면 GPS 좌표로 폴백
  final latitude = regionState.latitude ?? locationState.position.latitude;
  final longitude = regionState.longitude ?? locationState.position.longitude;

  final response = await repository.fetchRecommendations(
    uid: globalUser.uid,
    latitude: latitude,
    longitude: longitude,
    radiusKm: distanceRange.meters / 1000.0,
  );

  if (!response.isSuccess || response.data == null) {
    throw AppException(response.message ?? '추천 정보를 불러오지 못했습니다.');
  }

  final data = response.data!;
  final enhanced = _attachRecommendationScores(data, children);
  final selected = _selectPlaces(enhanced);
  return enhanced.copyWith(places: selected);
}

List<RecommendationPlace> _selectPlaces(DashboardRecommendationResponse data) {
  final random = Random();
  final primary = data.primaryPlace;

  final additionalCandidates = data.places
      .where((place) => primary == null || place.placeNo != primary.placeNo)
      .toList();

  additionalCandidates.shuffle(random);

  final result = <RecommendationPlace>[];
  if (primary != null) {
    result.add(primary);
  }

  for (final place in additionalCandidates) {
    if (result.length >= 4) break;
    if (result.any((item) => item.placeNo == place.placeNo)) continue;
    result.add(place);
  }

  if (result.length < 4) {
    final remaining = data.places
        .where((place) => result.every((item) => item.placeNo != place.placeNo))
        .toList();
    remaining.shuffle(random);
    for (final place in remaining) {
      if (result.length >= 4) break;
      result.add(place);
    }
  }

  return result;
}

DashboardRecommendationResponse _attachRecommendationScores(
  DashboardRecommendationResponse data,
  List<ChildProfile> children,
) {
  if (children.isEmpty) {
    return data;
  }

  RecommendationPlace _withScores(RecommendationPlace place) {
    final analysis = place.aiAnalysis;
    if (analysis == null) {
      return place;
    }
    final scores =
        RecommendationCalculationService.calculatePlaceRecommendation(
          children,
          analysis,
        );
    return place.copyWith(recommendationScores: scores);
  }

  final updatedPlaces = data.places.map(_withScores).toList();
  final updatedTop = data.topPlace != null
      ? _withScores(data.topPlace!)
      : (updatedPlaces.isNotEmpty
            ? updatedPlaces[Random().nextInt(updatedPlaces.length)]
            : null);

  final overall = updatedTop?.recommendationScores.overall ?? data.overallScore;
  final perChild = updatedTop?.recommendationScores.perChild ?? data.children;

  return data.copyWith(
    topPlace: updatedTop,
    places: updatedPlaces,
    overallScore: overall,
    children: perChild,
  );
}
