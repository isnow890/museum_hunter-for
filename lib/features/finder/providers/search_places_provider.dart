import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../places/models/places.dart';
import '../../places/providers/place_providers.dart';
import '../../../core/utils/place_utils.dart';

part 'search_places_provider.g.dart';

/// 사용자가 입력한 검색어를 저장하고 관리하는 `StateProvider`입니다.
///
/// UI의 검색 필드(`TextField` 등)와 연결되어, 사용자가 텍스트를 입력할 때마다
/// 이 프로바이더의 상태가 업데이트됩니다.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// 검색어에 따라 장소 목록을 필터링하여 제공하는 `FutureProvider`입니다.
///
/// `searchQueryProvider`와 `globalPlacesNotifierProvider`를 구독하여,
/// 검색어가 변경되거나 전체 장소 목록이 업데이트될 때마다 자동으로 재실행됩니다.
@riverpod
Future<List<FetchPlacesResponse>> searchPlaces(Ref ref) async {
  // 1. 사용자가 입력한 검색어를 가져옵니다.
  final query = ref.watch(searchQueryProvider);
  // 2. 앱 전역의 장소 목록 상태를 가져옵니다.
  final placesAsync = ref.watch(globalPlacesNotifierProvider);

  // 3. 전체 장소 데이터가 로딩 중이거나 오류가 발생한 경우, 빈 목록을 반환합니다.
  final places = placesAsync.valueOrNull;
  if (places == null) {
    return [];
  }

  // 4. 검색어가 비어 있으면, 빈 목록을 반환하여 아무것도 표시하지 않습니다.
  if (query.isEmpty) return [];

  // 5. 검색어를 공백 기준으로 분리하여 여러 개의 검색 조건으로 만듭니다. (예: "서울 국립" -> ["서울", "국립"])
  final searchTerms = query
      .toLowerCase()
      .split(' ')
      .where((term) => term.isNotEmpty)
      .toList();

  if (searchTerms.isEmpty) return [];

  // 6. 전체 장소 목록에서 각 장소의 이름과 타입이 모든 검색 조건을 포함하는지 확인합니다.
  return places.where((place) {
    final name = place.placeName.toLowerCase();
    final type = getPlaceTypeName(place.placeType).toLowerCase();
    final searchText = '$name $type'; // 이름과 타입을 합쳐서 검색 대상을 설정합니다.

    // `every`를 사용하여 모든 검색어(term)가 `searchText`에 포함되어야 `true`를 반환합니다. (AND 조건)
    return searchTerms.every((term) => searchText.contains(term));
  }).toList();
}
