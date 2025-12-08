import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/data.dart';
import '../../../../core/dio/dio_provider.dart';
import '../../../../core/models/api_response_model.dart';
import '../models/data4_library_models.dart';

part 'data4_library_repository.g.dart';

@riverpod
Data4LibraryApiRepository data4LibraryApiRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return Data4LibraryApiRepository(dio, baseUrl: '$baseUrl/Data4Library');
}

/// Data4Library API Retrofit Repository.
@RestApi()
abstract class Data4LibraryApiRepository {
  factory Data4LibraryApiRepository(Dio dio, {String baseUrl}) =
      _Data4LibraryApiRepository;

  /// 도서관 신착도서 조회
  @GET('/libraries/new-arrival-books')
  Future<ApiResponseModel<Data4LibraryNewArrivalBookResponse>>
  getNewArrivalBooks({
    @Query('libCode') required String libCode,
    @Query('searchDt') String? searchDt,
    @Query('pageSize') int pageSize = 100,
  });

  /// 도서관 통합정보 조회
  @GET('/libraries/info')
  Future<ApiResponseModel<Data4LibraryLibraryInfoResponse>> getLibraryInfo({
    @Query('libCode') required String libCode,
    @Query('region') String? region,
    @Query('dtlRegion') String? dtlRegion,
    @Query('pageNo') int pageNo = 1,
    @Query('pageSize') int pageSize = 10,
  });

  /// 도서관 인기 대출 도서 조회
  @GET('/books/popular')
  Future<ApiResponseModel<Data4LibraryPopularResponse>> getPopularBooks({
    @Query('libraryCode') required String libraryCode,
    @Query('from_age') int? fromAge,
    @Query('to_age') int? toAge,
    @Query('pageNo') int pageNo = 1,
    @Query('pageSize') int pageSize = 10,
  });

  /// 추천도서 조회 (다독자용/마니아용)
  @GET('/books/recommended')
  Future<ApiResponseModel<Data4LibraryRecommendedBooksResponse>>
      getRecommendedBooks({
    @Query('isbn13') required String isbn13,
    @Query('type') String type = 'reader',
  });
}
