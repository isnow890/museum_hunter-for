import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/data.dart';
import '../../../core/dio/dio_provider.dart';
import '../../../core/models/api_response_model.dart';
import '../models/common_tourism.dart';
// import '../models/tourism_integrated.dart';
import '../models/tourism_intro.dart';
import '../models/tourism_intro_detail.dart';
import '../models/tourism_nearby.dart';
import '../models/tourism_repeat_info.dart';

part 'tourism_repository.g.dart';

@riverpod
TourismRepository tourismRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return TourismRepository(dio, baseUrl: '$baseUrl/tourism');
}

@RestApi()
abstract class TourismRepository {
  factory TourismRepository(Dio dio, {String baseUrl}) = _TourismRepository;

  @GET('/nearby')
  Future<ApiResponseModel<NearbyTourismResponse>> fetchNearby({
    @Query('mobileOS') required String mobileOs,
    @Query('mapX') required double mapX,
    @Query('mapY') required double mapY,
    @Query('radius') required int radius,
    @Query('arrange') String? arrange,
    @Query('contentTypeId') int? contentTypeId,
    @Query('cat1') String? cat1,
    @Query('cat2') String? cat2,
    @Query('cat3') String? cat3,
    @Query('numOfRows') int? numOfRows,
    @Query('pageNo') int? pageNo,
  });

  @GET('/common')
  Future<ApiResponseModel<CommonTourismResponse>> fetchCommon({
    @Query('mobileOS') required String mobileOs,
    @Query('contentId') required String contentId,
  });

  @GET('/intro')
  Future<ApiResponseModel<TourismIntroResponse>> fetchIntro({
    @Query('mobileOS') required String mobileOs,
    @Query('contentId') required String contentId,
    @Query('contentTypeId') required String contentTypeId,
  });

  @GET('/repeat-info')
  Future<ApiResponseModel<TourismRepeatInfoResponse>> fetchRepeatInfo({
    @Query('mobileOS') required String mobileOs,
    @Query('contentId') required String contentId,
    @Query('contentTypeId') required String contentTypeId,
    @Query('numOfRows') int? numOfRows,
    @Query('pageNo') int? pageNo,
  });

  @GET('/intro/detail/{contentId}')
  Future<ApiResponseModel<TourismIntroDetailDto>> fetchIntroDetail({
    @Path('contentId') required String contentId,
    @Query('contentTypeId') required String contentTypeId,
    @Query('mobileOS') String? mobileOS,
  });

  // @GET('/integrated/{contentId}')
  // Future<ApiResponseModel<TourismIntegratedResponse>> fetchIntegrated({
  //   @Path('contentId') required String contentId,
  //   @Query('contentTypeId') required String contentTypeId,
  // });
}
