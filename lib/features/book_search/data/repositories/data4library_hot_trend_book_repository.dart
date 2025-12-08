import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/data.dart';
import '../../../../core/dio/dio_provider.dart';
import '../../../../core/models/api_response_model.dart';
import '../../../../core/utils/util_extensions.dart';
import '../models/data4library_hot_trend_books_model.dart';

part 'data4library_hot_trend_book_repository.g.dart';

@riverpod
Data4LibraryHotTrendBookRepository data4LibraryHotTrendBookRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return Data4LibraryHotTrendBookRepository(
    dio,
    baseUrl: '$baseUrl/data4Library',
  );
}

/// Data4Library 인기 급상승 도서 API Retrofit Repository.
@RestApi()
abstract class Data4LibraryHotTrendBookRepository {
  factory Data4LibraryHotTrendBookRepository(Dio dio, {String baseUrl}) =
      _Data4LibraryHotTrendBookRepository;

  /// 인기 급상승 도서 조회
  @GET('/libraries/hot-trend-books')
  Future<ApiResponseModel<Data4LibraryHotTrendBooksResponse>> getHotTrendBooks({
    @Query('searchDt') required String searchDt,
  });
}

extension Data4LibraryHotTrendBookRepositoryX
    on Data4LibraryHotTrendBookRepository {
  /// 오늘 날짜(yyyy-MM-dd) 기준 인기 급상승 도서를 조회합니다.
  Future<ApiResponseModel<Data4LibraryHotTrendBooksResponse>>
  getHotTrendBooksForToday() {
    final today = DateTime.now().dateTimeToString();
    return getHotTrendBooks(searchDt: today);
  }
}
