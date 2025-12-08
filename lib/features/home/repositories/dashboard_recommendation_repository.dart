import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/data.dart';
import '../../../core/dio/dio_provider.dart';
import '../../../core/models/api_response_model.dart';
import '../models/dashboard_recommendation.dart';

part 'dashboard_recommendation_repository.g.dart';

/// 추천 API(`GET /dashboard/recommendations`) 호출용 Retrofit repository를 제공합니다.
@riverpod
DashboardRecommendationRepository dashboardRecommendationRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return DashboardRecommendationRepository(dio, baseUrl: '$baseUrl/dashboard');
}

/// Dashboard 추천 API 엔드포인트 정의
@RestApi()
abstract class DashboardRecommendationRepository {
  factory DashboardRecommendationRepository(Dio dio, {String baseUrl}) =
      _DashboardRecommendationRepository;

  @GET('/recommendations')
  Future<ApiResponseModel<DashboardRecommendationResponse>>
  fetchRecommendations({
    @Query('uid') required String uid,
    @Query('latitude') double? latitude,
    @Query('longitude') double? longitude,
    @Query('radiusKm') double? radiusKm,
  });
}
