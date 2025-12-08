import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/data.dart';
import '../../../../core/dio/dio_provider.dart';
import '../../../../core/models/api_response_model.dart';
import '../models/library_book_info_model.dart';

part 'nearby_library_repository.g.dart';

@riverpod
NearbyLibraryApiRepository nearbyLibraryApiRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return NearbyLibraryApiRepository(dio, baseUrl: '$baseUrl/Library');
}

/// ISBN 기반 주변 도서관 정보를 조회하는 Retrofit Repository.
@RestApi()
abstract class NearbyLibraryApiRepository {
  factory NearbyLibraryApiRepository(Dio dio, {String baseUrl}) =
      _NearbyLibraryApiRepository;

  @GET('/books/{isbn}/book-info')
  Future<ApiResponseModel<List<LibraryBookInfoModel>>> findLibrariesByIsbn({
    @Path('isbn') required String isbn,
    @Query('lat') required double lat,
    @Query('lng') required double lng,
    @Query('libraryCount') int? libraryCount,
  });
}
