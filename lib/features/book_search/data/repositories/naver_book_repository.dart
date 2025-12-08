import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/data.dart';
import '../../../../core/dio/dio_provider.dart';
import '../../../../core/models/api_response_model.dart';
import '../models/naver_book_models.dart';

part 'naver_book_repository.g.dart';

@riverpod
NaverBookApiRepository naverBookApiRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return NaverBookApiRepository(dio, baseUrl: '$baseUrl/Naver');
}

/// 네이버 책 검색 API Retrofit Repository.
@RestApi()
abstract class NaverBookApiRepository {
  factory NaverBookApiRepository(Dio dio, {String baseUrl}) =
      _NaverBookApiRepository;

  @GET('/books')
  Future<ApiResponseModel<NaverBookResponseModel>> searchBooks({
    @Query('query') required String query,
    @Query('sort') String sort = 'sim',
    @Query('display') int display = 10,
    @Query('start') int start = 1,
  });
}
