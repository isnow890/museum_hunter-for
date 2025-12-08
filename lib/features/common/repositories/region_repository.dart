import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/data.dart';
import '../../../core/dio/dio_provider.dart';
import '../../../core/models/api_response_model.dart';
import '../models/regions.dart';

part 'region_repository.g.dart';

@riverpod
RegionRepository regionRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return RegionRepository(dio, baseUrl: '$baseUrl/region');
}

@RestApi()
abstract class RegionRepository {
  factory RegionRepository(Dio dio, {String baseUrl}) = _RegionRepository;

  @GET('')
  Future<ApiResponseModel<List<FetchRegionResponse>>> fetchRegions();

  @GET('/current')
  Future<ApiResponseModel<FetchCurrentLocationRegionResponse?>>
  fetchCurrentLocationRegion({
    @Query('latitude') required double latitude,
    @Query('longitude') required double longitude,
  });
}
