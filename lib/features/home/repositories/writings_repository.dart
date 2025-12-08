import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/data.dart';
import '../../../core/dio/dio_provider.dart';
import '../../../core/models/api_response_model.dart';
import '../../common/models/common.dart';

part 'writings_repository.g.dart';

@riverpod
WritingsRepository writingsRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return WritingsRepository(dio, baseUrl: '$baseUrl/writings');
}

@RestApi()
abstract class WritingsRepository {
  factory WritingsRepository(Dio dio, {String baseUrl}) = _WritingsRepository;

  @GET('/{writing_type}')
  // // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel<List<WritingsResponse>?>> fetchWritings(
    @Path('writing_type') String writingType,
  );
}
