import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/local/library_database.dart';
import '../data/repositories/library_repository.dart';

part 'library_provider.g.dart';

/// 도서관 목록 실시간 조회 Provider (keepAlive)
///
/// 앱이 실행되는 동안 계속 유지되며, 약 1500개 도서관 데이터를 메모리에 보관합니다.
/// 예상 메모리 사용량: ~2-3MB
@Riverpod(keepAlive: true)
Stream<List<Library>> libraries(Ref ref) {
  final repository = ref.watch(libraryDatabaseRepositoryProvider.notifier);
  return repository.watchLibraries();
}

/// 도서관 동기화 Provider
///
/// UI에서 도서관 데이터 동기화를 트리거할 때 사용합니다.
/// SplashScreen에서 앱 시작 시 자동으로 호출됩니다.
@Riverpod(keepAlive: true)
class LibrarySync extends _$LibrarySync {
  @override
  FutureOr<void> build() {}

  /// 도서관 데이터 동기화
  ///
  /// - 첫 실행: 전체 도서관 데이터 다운로드 (~1500건)
  /// - 이후 실행: 마지막 업데이트 이후 변경된 데이터만 다운로드
  Future<void> sync() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(libraryDatabaseRepositoryProvider.notifier);
      await repository.syncLibraries();
    });
  }

  /// 마지막 동기화 날짜 조회
  Future<DateTime?> getLastSyncDate() async {
    final repository = ref.read(libraryDatabaseRepositoryProvider.notifier);
    return repository.getLastUpdatedDate();
  }
}

/// 도서관 검색 Provider
///
/// 도서관 이름이나 주소로 검색할 때 사용합니다.
@riverpod
class LibrarySearch extends _$LibrarySearch {
  @override
  FutureOr<List<Library>> build() {
    return [];
  }

  /// 도서관 이름 또는 주소로 검색
  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(libraryDatabaseRepositoryProvider.notifier);
      return repository.searchLibraries(query);
    });
  }

  /// 검색 결과 초기화
  void clear() {
    state = const AsyncValue.data([]);
  }
}

/// 근처 도서관 검색 Provider
///
/// 현재 위치 기반으로 근처 도서관을 찾을 때 사용합니다.
@riverpod
class NearbyLibraries extends _$NearbyLibraries {
  @override
  FutureOr<List<Library>> build() {
    return [];
  }

  /// 근처 도서관 검색
  ///
  /// [latitude]: 위도
  /// [longitude]: 경도
  /// [radiusKm]: 검색 반경 (기본: 5km)
  Future<void> searchNearby({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(libraryDatabaseRepositoryProvider.notifier);
      return repository.searchNearbyLibraries(
        latitude: latitude,
        longitude: longitude,
        radiusKm: radiusKm,
      );
    });
  }

  /// 검색 결과 초기화
  void clear() {
    state = const AsyncValue.data([]);
  }
}
