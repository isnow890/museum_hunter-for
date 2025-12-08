import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/place_utils.dart';
import '../../places/models/places.dart';
import '../../places/providers/place_providers.dart';
import '../models/search_option_model.dart';

part 'famous_places_provider.g.dart';

/// 유명한 장소 목록을 제공하는 프로바이더
/// sortBy 파라미터에 따라 다른 정렬 기준으로 상위 4개 장소를 반환
@riverpod
Future<List<FetchPlacesResponse>> famousPlaces(Ref ref, SortBy sortBy) async {
  // 캐시 유지 시간 설정 (5분)
  ref.keepAlive();

  // 오늘 날짜의 시작과 끝을 고정
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final response = await ref.read(
    placesListNotifierProvider(
      fromDate: today,
      toDate: today,
      sortBy: sortBy.name,
      placeTypes: supportedPlaceTypesString,
    ).future,
  );

  final places = response.places;

  return places.take(4).toList();
}
