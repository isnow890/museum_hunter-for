import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart' hide Headers;

import '../../../core/constants/data.dart';
import '../../../core/dio/dio_provider.dart';
import '../../../core/models/api_response_model.dart';
import '../../common/models/common.dart';

part 'holiday_repository.g.dart';

@RestApi() // baseUrl 추가
abstract class HolidayRepository {
  factory HolidayRepository(Dio dio, {String baseUrl}) = _HolidayRepository;

  @GET('')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel<List<HolidayResponse>>> getHolidays();
}

@riverpod
HolidayRepository holidayRepository(Ref ref) {
  final dio = ref.read(dioProvider);
  return HolidayRepository(dio, baseUrl: '$baseUrl/holidays');
}
