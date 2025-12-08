import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/data.dart';
import '../../../../core/dio/dio_provider.dart';
import '../../../../core/models/api_response_model.dart';
import '../models/favorites.dart';

part 'favorite_repository.g.dart';

@riverpod
FavoriteRepository favoriteRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return FavoriteRepository(dio, baseUrl: '$baseUrl/favorites');
}

@RestApi() // favorites를 기본 URL로 사용
abstract class FavoriteRepository {
  // Dio 객체를 사용하여 FavoriteRepository 인스턴스를 생성하는 팩토리 생성자
  factory FavoriteRepository(Dio dio, {String baseUrl}) = _FavoriteRepository;

  // 즐겨찾기 추가 API
  @POST('')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel> addFavorite({
    @Body() required AddFavoriteRequest model,
  });

  // 즐겨찾기 삭제 API
  @DELETE('/{uid}/{placeNo}')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel> deleteFavorite({
    @Path('uid') required String uid,
    @Path('placeNo') required int placeNo, // placeNo를 정수형으로 사용
  });

  // 특정 즐겨찾기 조회 API
  @GET('/{uid}')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel<List<FavoriteResponse>>> getFavorite({
    @Path('uid') required String uid,
    // @Path('placeNo') required int placeNo, // placeNo를 정수형으로 사용
  });
}
