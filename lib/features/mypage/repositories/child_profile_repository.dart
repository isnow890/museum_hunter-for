import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/constants/data.dart';
import '../../../core/dio/dio_provider.dart';
import '../../../core/models/api_response_model.dart';
import '../models/child_profile.dart';

part 'child_profile_repository.g.dart';

@riverpod
ChildProfileRepository childProfileRepository(Ref ref) {
  final dio = ref.read(dioProvider);
  return ChildProfileRepository(dio, baseUrl: '$baseUrl/children');
}

@RestApi()
abstract class ChildProfileRepository {
  factory ChildProfileRepository(Dio dio, {String? baseUrl}) =
      _ChildProfileRepository;

  /// 자녀 목록 조회
  @GET('')
  Future<ApiResponseModel<List<ChildProfile>>> getChildren(
    @Query('uid') String uid,
  );

  /// 자녀 일괄 등록/교체
  @POST('/bulk')
  Future<ApiResponseModel<ChildrenBulkResponse>> bulkCreateChildren(
    @Body() ChildrenBulkRequest request,
  );

  /// 자녀 개별 추가
  @POST('')
  Future<ApiResponseModel<ChildProfile>> createChild(
    @Body() ChildCreateDto request,
  );

  /// 자녀 개별 수정
  @PUT('/{id}')
  Future<ApiResponseModel<ChildProfile>> updateChild(
    @Path('id') int childId,
    @Body() ChildUpdateDto request,
  );

  /// 자녀 개별 삭제
  @DELETE('/{id}')
  Future<ApiResponseModel> deleteChild(@Path('id') int childId);
}
