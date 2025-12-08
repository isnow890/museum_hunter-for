import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/utils/auth_guard.dart';
import '../../finder/providers/visible_places_provider.dart';
import '../data/models/favorites.dart';
import '../../places/models/places.dart';
import '../data/repositories/favorite_repository.dart';
import '../../places/providers/place_providers.dart';

part 'favorite_notifier_provider.g.dart';

class FavoriteListState {
  const FavoriteListState({
    this.places = const [],
    this.favoriteFlags = const {},
  });

  final List<FetchPlacesResponse> places;
  final Map<int, bool> favoriteFlags;

  FavoriteListState copyWith({
    List<FetchPlacesResponse>? places,
    Map<int, bool>? favoriteFlags,
  }) {
    return FavoriteListState(
      places: places ?? this.places,
      favoriteFlags: favoriteFlags ?? this.favoriteFlags,
    );
  }
}

final favoriteFlagsProvider = Provider<Map<int, bool>>((ref) {
  final favorites = ref.watch(favoriteListProvider);
  return favorites.maybeWhen(
    data: (data) => data.favoriteFlags,
    orElse: () => favorites.valueOrNull?.favoriteFlags ?? const {},
  );
});

@Riverpod(keepAlive: true)
class FavoriteList extends _$FavoriteList {
  @override
  FutureOr<FavoriteListState> build() async {
    final places = await _loadFavorites();
    return _buildState(places);
  }

  Future<List<FetchPlacesResponse>> _loadFavorites() async {
    final data = await Future.wait([
      Future.delayed(const Duration(milliseconds: 1500)),
      ref
          .read(
            placesListNotifierProvider(isFavorite: true, limit: 99999).future,
          ),
    ]).then((results) => results[1]);

    return data.places;
  }

  FavoriteListState _buildState(List<FetchPlacesResponse> places) {
    final favoritesMap = <int, bool>{
      for (final place in places) place.placeNo: true,
    };

    return FavoriteListState(
      places: places,
      favoriteFlags: favoritesMap,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading<FavoriteListState>().copyWithPrevious(state);
    state = await AsyncValue.guard(() async {
      final places = await _loadFavorites();
      return _buildState(places);
    });
  }

  void setFavoriteFlag(int placeNo, bool isFavorite) {
    final current = state.valueOrNull ?? const FavoriteListState();
    state = AsyncData(
      current.copyWith(
        favoriteFlags: {...current.favoriteFlags, placeNo: isFavorite},
      ),
    );
  }

  void setBatchFavorites(Map<int, bool> favorites) {
    final current = state.valueOrNull ?? const FavoriteListState();
    final merged = Map<int, bool>.from(current.favoriteFlags);
    merged.addAll(favorites);
    state = AsyncData(current.copyWith(favoriteFlags: merged));
  }

  bool isFavorite(int placeNo) {
    final flags = state.valueOrNull?.favoriteFlags ?? const {};
    return flags[placeNo] ?? false;
  }

  void clear() {
    state = const AsyncData(FavoriteListState());
  }
}

@riverpod
FutureOr<void> processFavorite(
  Ref ref, {
  required int placeNo,
  required bool isFavorite,
  bool? rebuild = false,
}) async {
  final repo = await ref.read(favoriteRepositoryProvider);
  final uid = guardWithAuth(ref);

  if (isFavorite) {
    await repo.addFavorite(
      model: AddFavoriteRequest(uid: uid, placeNo: placeNo),
    );
  } else {
    await repo.deleteFavorite(uid: uid, placeNo: placeNo);
  }

  // 로컬 즐겨찾기 상태를 즉시 반영해 UI 깜빡임 최소화
  ref.read(favoriteListProvider.notifier).setFavoriteFlag(placeNo, isFavorite);

  if (rebuild == true) {
    ref.invalidate(placesListNotifierProvider);
    ref.invalidate(visiblePlacesProvider);
  }

  // 서버 상태 동기화를 위해 새로고침
  await ref.read(favoriteListProvider.notifier).refresh();
}
