import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../../core/constants/data.dart';
import '../../../../../core/dio/dio_provider.dart';
import '../../../../../core/models/api_response_model.dart';
import '../models/library_popular_models.dart';

part 'library_popular_repository.g.dart';

@riverpod
LibraryPopularApiRepository libraryPopularApiRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return LibraryPopularApiRepository(dio, baseUrl: '$baseUrl/data4Library');
}

/// 도서관 인기 도서/상세/소장 여부 조회용 Retrofit Repository.
@RestApi()
abstract class LibraryPopularApiRepository {
  factory LibraryPopularApiRepository(Dio dio, {String baseUrl}) =
      _LibraryPopularApiRepository;

  /// 도서관 책 소장/대출 가능 여부 조회.
  @GET('/books/existence')
  Future<ApiResponseModel<LibraryBookExistenceModel>> checkBookExistence({
    @Query('isbn') required String isbn,
    @Query('libraryCode') String? libraryCode,
    @Query('region') String? region,
  });

  /// 도서 상세 정보 및 대출 요약 조회.
  @GET('/books/detail')
  Future<ApiResponseModel<LibraryBookDetailModel>> getBookDetail({
    @Query('isbn13') required String isbn13,
    @Query('loaninfoYN') String? loanInfoYn,
    @Query('displayInfo') String? displayInfo,
    @Query('format') String? format,
  });

  /// 도서관별 인기대출도서 조회 (단일 호출로 모든 연령대).
  @GET('/libraries/popular-books')
  Future<ApiResponseModel<LibraryPopularBooksByLibraryModel>>
  getPopularBooksByLibrary({@Query('libCode') required String libCode});

  /// 도서관별 통합정보 조회.
  @GET('/libraries/info')
  Future<ApiResponseModel<LibraryInfoModel>> getLibraryInfo({
    @Query('libCode') required String libCode,
  });
}
