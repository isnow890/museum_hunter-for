import 'package:dio/dio.dart' hide Headers;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/data.dart';
import '../../../../core/dio/dio_provider.dart';
import '../../../../core/models/api_response_model.dart';
import '../local/library_database.dart';
import '../models/library_response.dart';
import '../models/library_model_extension.dart';

part 'library_repository.g.dart';

@riverpod
LibraryApiRepository libraryApiRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return LibraryApiRepository(dio, baseUrl: '$baseUrl/library');
}

/// 도서관 API Repository (Retrofit)
@RestApi()
abstract class LibraryApiRepository {
  factory LibraryApiRepository(Dio dio, {String baseUrl}) =
      _LibraryApiRepository;

  /// 도서관 전체 목록 조회
  ///
  /// [updatedAt]: yyyyMMdd 형식의 날짜 (null이면 전체 조회)
  @GET('/all')
  Future<ApiResponseModel<List<LibraryResponse>>> getAllLibraries({
    @Query('updatedAt') String? updatedAt,
  });
}

/// 도서관 로컬 데이터베이스 Repository
@riverpod
class LibraryDatabaseRepository extends _$LibraryDatabaseRepository {
  late final LibraryDatabase _database;

  @override
  FutureOr<void> build() {
    _database = LibraryDatabase.instance;
  }

  /// 도서관 데이터 동기화
  ///
  /// - 로컬 DB가 비어있으면 전체 데이터 다운로드
  /// - 로컬 DB에 데이터가 있으면 마지막 업데이트 이후 변경된 데이터만 다운로드
  Future<void> syncLibraries() async {
    final apiRepo = ref.read(libraryApiRepositoryProvider);

    try {
      // 마지막 업데이트 날짜 조회
      final lastUpdated = await _database.getLastUpdatedDate();

      // yyyyMMdd 형식으로 변환 (예: 20250130)
      final updatedAtParam = lastUpdated
          ?.toIso8601String()
          .substring(0, 10)
          .replaceAll('-', '');

      debugPrint(
        '📚 도서관 동기화 시작: ${lastUpdated != null ? "증분 동기화 (since: $updatedAtParam)" : "전체 동기화"}',
      );

      // API 호출
      final response = await apiRepo.getAllLibraries(updatedAt: updatedAtParam);

      if (!response.isSuccess || response.data == null) {
        throw Exception(response.message ?? '도서관 데이터 조회 실패');
      }

      final libraries = response.data!;

      // LibraryModel을 Drift Companion으로 변환
      final companions = libraries.map((model) => model.toCompanion()).toList();

      debugPrint('📚 받은 도서관 데이터: ${companions.length}건');

      // DB 저장 (초기 동기화 vs 증분 동기화)
      if (lastUpdated == null) {
        // 초기 동기화: 전체 삽입
        await _database.saveAllLibraries(companions);
        debugPrint('✅ 도서관 초기 동기화 완료: ${companions.length}건 저장');
      } else {
        // 증분 동기화: 업데이트 또는 삽입
        await _database.upsertLibraries(companions);
        debugPrint('✅ 도서관 증분 동기화 완료: ${companions.length}건 업데이트');
      }
    } catch (e, st) {
      debugPrint('❌ 도서관 동기화 실패: $e');
      debugPrint('Stack trace: $st');
      rethrow;
    }
  }

  /// 모든 도서관 실시간 조회 (Stream)
  Stream<List<Library>> watchLibraries() {
    return _database.watchAllLibraries();
  }

  /// 도서관 이름으로 검색
  Future<List<Library>> searchLibraries(String query) {
    return _database.searchLibraries(query);
  }

  /// 근처 도서관 검색
  Future<List<Library>> searchNearbyLibraries({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
  }) {
    return _database.searchNearbyLibraries(
      latitude: latitude,
      longitude: longitude,
      radiusKm: radiusKm,
    );
  }

  /// 모든 도서관 조회 (한 번만)
  Future<List<Library>> getAllLibraries() {
    return _database.getAllLibraries();
  }

  /// 마지막 업데이트 날짜 조회
  Future<DateTime?> getLastUpdatedDate() {
    return _database.getLastUpdatedDate();
  }
}
