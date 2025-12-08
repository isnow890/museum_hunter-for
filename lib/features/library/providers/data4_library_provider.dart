import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/models/data4_library_models.dart';
import '../data/repositories/data4_library_repository.dart';

part 'data4_library_provider.g.dart';

/// Data4Library 신착도서 조회 Provider
@riverpod
class Data4LibraryNewArrivalBooksNotifier extends _$Data4LibraryNewArrivalBooksNotifier {
  @override
  Future<Data4LibraryNewArrivalBookResponse?> build({
    required String libCode,
    String? searchDt,
    int pageSize = 100,
  }) async {
    debugPrint('📚 Data4LibraryNewArrivalBooksNotifier build 호출: libCode=$libCode');
    return _fetchNewArrivalBooks(libCode, searchDt, pageSize);
  }

  /// 신착도서 조회
  Future<void> fetchNewArrivalBooks({
    required String libCode,
    String? searchDt,
    int pageSize = 100,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async => _fetchNewArrivalBooks(libCode, searchDt, pageSize),
    );
  }

  Future<Data4LibraryNewArrivalBookResponse?> _fetchNewArrivalBooks(
    String libCode,
    String? searchDt,
    int pageSize,
  ) async {
    debugPrint('📚 _fetchNewArrivalBooks 호출: libCode=$libCode');
    try {
      final repository = ref.watch(data4LibraryApiRepositoryProvider);
      debugPrint('📚 repository 준비 완료');

      // 10초 타임아웃 설정
      final response = await repository
          .getNewArrivalBooks(
            libCode: libCode,
            searchDt: searchDt,
            pageSize: pageSize,
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              debugPrint('📚 신착도서 조회 타임아웃 (10초) - 조용히 처리');
              throw TimeoutException('신착도서 조회 시간 초과');
            },
          );

      debugPrint('📚 API 응답 받음: isSuccess=${response.isSuccess}');

      if (response.isSuccess && response.data != null) {
        debugPrint('📚 신착도서 데이터: ${response.data?.books.length}권');
        return response.data;
      }
      debugPrint('📚 응답 데이터 없음');
      return null;
    } on TimeoutException catch (e) {
      // 타임아웃은 조용히 처리 (에러 토스트 방지)
      debugPrint('📚 신착도서 조회 타임아웃: $e');
      return null;
    } catch (e) {
      // 기타 네트워크 에러도 조용히 처리
      debugPrint('📚 신착도서 조회 중 예외: $e');
      return null;
    }
  }
}

/// Data4Library 도서관 정보 조회 Provider
@riverpod
class Data4LibraryLibraryInfoNotifier extends _$Data4LibraryLibraryInfoNotifier {
  @override
  Future<Data4LibraryLibraryInfoResponse?> build({
    required String libCode,
    String? region,
    String? dtlRegion,
    int pageNo = 1,
    int pageSize = 10,
  }) async {
    return _fetchLibraryInfo(libCode, region, dtlRegion, pageNo, pageSize);
  }

  /// 도서관 정보 조회
  Future<void> fetchLibraryInfo({
    required String libCode,
    String? region,
    String? dtlRegion,
    int pageNo = 1,
    int pageSize = 10,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async => _fetchLibraryInfo(libCode, region, dtlRegion, pageNo, pageSize),
    );
  }

  Future<Data4LibraryLibraryInfoResponse?> _fetchLibraryInfo(
    String libCode,
    String? region,
    String? dtlRegion,
    int pageNo,
    int pageSize,
  ) async {
    try {
      final repository = ref.watch(data4LibraryApiRepositoryProvider);
      final response = await repository.getLibraryInfo(
        libCode: libCode,
        region: region,
        dtlRegion: dtlRegion,
        pageNo: pageNo,
        pageSize: pageSize,
      );

      if (response.isSuccess && response.data != null) {
        return response.data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

/// Data4Library 인기 도서 조회 Provider
@Riverpod(keepAlive: true)
class Data4LibraryPopularBooksNotifier
    extends _$Data4LibraryPopularBooksNotifier {
  @override
  Future<Data4LibraryPopularResponse?> build({
    required String libraryCode,
    int? fromAge,
    int? toAge,
    int pageNo = 1,
    int pageSize = 10,
  }) async {
    debugPrint(
      '📚 Data4LibraryPopularBooksNotifier build 호출: libraryCode=$libraryCode, fromAge=$fromAge, toAge=$toAge',
    );
    return _fetchPopularBooks(libraryCode, fromAge, toAge, pageNo, pageSize);
  }

  /// 인기 도서 조회
  Future<void> fetchPopularBooks({
    required String libraryCode,
    int? fromAge,
    int? toAge,
    int pageNo = 1,
    int pageSize = 10,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async =>
          _fetchPopularBooks(libraryCode, fromAge, toAge, pageNo, pageSize),
    );
  }

  Future<Data4LibraryPopularResponse?> _fetchPopularBooks(
    String libraryCode,
    int? fromAge,
    int? toAge,
    int pageNo,
    int pageSize,
  ) async {
    debugPrint(
      '📚 _fetchPopularBooks 호출: libraryCode=$libraryCode, fromAge=$fromAge, toAge=$toAge',
    );
    try {
      final repository = ref.watch(data4LibraryApiRepositoryProvider);
      debugPrint('📚 repository 준비 완료');
      final response = await repository.getPopularBooks(
        libraryCode: libraryCode,
        fromAge: fromAge,
        toAge: toAge,
        pageNo: pageNo,
        pageSize: pageSize,
      );
      debugPrint('📚 API 응답 받음: isSuccess=${response.isSuccess}');

      if (response.isSuccess && response.data != null) {
        debugPrint('📚 인기 도서 데이터: ${response.data?.books.length}권');
        return response.data;
      }
      debugPrint('📚 응답 데이터 없음');
      return null;
    } catch (e) {
      debugPrint('📚 인기 도서 조회 중 예외: $e');
      return null;
    }
  }
}

/// Data4Library 추천도서 조회 Provider (다독자/마니아)
@riverpod
class Data4LibraryRecommendedBooksNotifier
    extends _$Data4LibraryRecommendedBooksNotifier {
  @override
  Future<Data4LibraryRecommendedBooksResponse?> build({
    required String isbn13,
    String type = 'reader',
  }) async {
    debugPrint(
      '📚 Data4LibraryRecommendedBooksNotifier build 호출: isbn13=$isbn13, type=$type',
    );
    return _fetchRecommendedBooks(isbn13, type);
  }

  /// 추천도서 조회
  Future<void> fetchRecommendedBooks({
    required String isbn13,
    String type = 'reader',
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async => _fetchRecommendedBooks(isbn13, type),
    );
  }

  Future<Data4LibraryRecommendedBooksResponse?> _fetchRecommendedBooks(
    String isbn13,
    String type,
  ) async {
    debugPrint('📚 _fetchRecommendedBooks 호출: isbn13=$isbn13, type=$type');
    try {
      final repository = ref.watch(data4LibraryApiRepositoryProvider);
      debugPrint('📚 repository 준비 완료');

      // 10초 타임아웃 설정 (데이터 편차가 크므로)
      final response = await repository
          .getRecommendedBooks(
            isbn13: isbn13,
            type: type,
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              debugPrint('📚 추천도서 조회 타임아웃 (10초) - 조용히 처리');
              throw TimeoutException('추천도서 조회 시간 초과');
            },
          );

      debugPrint('📚 API 응답 받음: isSuccess=${response.isSuccess}');

      if (response.isSuccess && response.data != null) {
        debugPrint('📚 추천도서 데이터: ${response.data?.books.length}권');
        return response.data;
      }
      debugPrint('📚 응답 데이터 없음');
      return null;
    } on TimeoutException catch (e) {
      // 타임아웃은 조용히 처리 (에러 토스트 방지)
      debugPrint('📚 추천도서 조회 타임아웃: $e');
      return null;
    } catch (e) {
      // 기타 네트워크 에러도 조용히 처리
      debugPrint('📚 추천도서 조회 중 예외: $e');
      return null;
    }
  }
}
