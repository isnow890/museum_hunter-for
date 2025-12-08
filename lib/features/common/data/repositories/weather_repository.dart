import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/data.dart';
import '../../../../core/dio/dio_provider.dart';
import '../../../../core/models/api_response_model.dart';
import '../models/weather_models.dart';

part 'weather_repository.g.dart';

@riverpod
WeatherApiRepository weatherApiRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return WeatherApiRepository(dio, baseUrl: '$baseUrl/weather');
}

/// 날씨 API Repository (Retrofit)
@RestApi()
abstract class WeatherApiRepository {
  factory WeatherApiRepository(Dio dio, {String baseUrl}) =
      _WeatherApiRepository;

  /// 현재 날씨 정보 조회
  ///
  /// [latitude]: 위도 (기본: 37.5665 - 서울시청)
  /// [longitude]: 경도 (기본: 126.9780 - 서울시청)
  @GET('/current')
  Future<ApiResponseModel<WeatherResponse>> getCurrentWeather({
    @Query('latitude') double? latitude,
    @Query('longitude') double? longitude,
  });
}
