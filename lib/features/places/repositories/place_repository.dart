import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/data.dart';
import '../../../core/dio/dio_provider.dart';
import '../../../core/models/api_response_model.dart';
import '../../details/models/details.dart';
import '../models/places.dart';
import '../../visited/data/models/visited_models.dart';

part 'place_repository.g.dart';

@riverpod
PlaceRepository placeRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return PlaceRepository(dio, baseUrl: '$baseUrl/place');
}

@RestApi()
abstract class PlaceRepository {
  factory PlaceRepository(Dio dio, {String baseUrl}) = _PlaceRepository;

  @GET('/list')
  Future<ApiResponseModel<PaginatedPlacesResponse>> fetchPlaces({
    @Query('uid') String? uid,
    @Query('fromDate') String? fromDate,
    @Query('toDate') String? toDate,
    @Query('isReservationRequired') bool? isReservationRequired,
    @Query('query') String? query,
    @Query('isFavorite') bool? isFavorite,
    @Query('canReservation') bool? canReservation,
    @Query('isForFree') bool? isForFree,
    @Query('sortBy') String? sortBy,
    @Query('latitude') double? latitude,
    @Query('longitude') double? longitude,
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('excludeVisited') bool? excludeVisited,
    @Query('placeTypes')
    String? placeTypes, //아무것도 안넣으면 전체 place 검색. 각 placetype은 ,로 구분 예) 1,2,4
  });

  @GET('/one/{placeNo}')
  Future<ApiResponseModel<FetchPlacesResponse?>> fetchPlace({
    @Query('uid') String? uid,
    @Path('placeNo') required int placeNo,
    @Query('readCount') bool? readCount,
    @Query('fromDate') String? fromDate,
    @Query('toDate') String? toDate,
    @Query('latitude') double? latitude,
    @Query('longitude') double? longitude,
    @Query('excludeVisited') bool? excludeVisited,
  });

  @GET('/status')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel<List<FetchReservationStatusResponse>?>>
  fetchPlaceStatus({
    @Query('uid') String? uid,
    @Query('placeNo') required int placeNo,
    @Query('date') required String date,
  });

  @GET('/calendar/{placeNo}')
  Future<ApiResponseModel<List<FetchReservationCalendarResponse>?>>
  fetchPlaceCalendar({@Path('placeNo') required int placeNo});

  // 방문 기록 추가
  @POST('/visited')
  Future<ApiResponseModel<void>> addVisited({
    @Body() required AddVisitedRequest visitedData,
  });

  // 방문 기록 삭제
  @DELETE('/visited/{uid}/{placeNo}')
  Future<ApiResponseModel<void>> deleteVisited({
    @Path('uid') required String uid,
    @Path('placeNo') required int placeNo,
  });

  // 방문 목록 조회
  @GET('/visited/{uid}')
  Future<ApiResponseModel<List<VisitedItemData>?>> getVisited({
    @Path('uid') required String uid,
  });

  // 방문 상세 목록 조회 (날짜별 그룹화)
  @GET('/visited/details/{uid}')
  Future<ApiResponseModel<List<VisitedGroupByDate>?>> getVisitedDetails({
    @Path('uid') required String uid,
  });
}
