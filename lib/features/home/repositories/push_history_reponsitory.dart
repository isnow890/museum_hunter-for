import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/data.dart';
import '../../../core/dio/dio_provider.dart';
import '../../../core/models/api_response_model.dart';
import '../models/push_history/push_history_response_model.dart';

part 'push_history_reponsitory.g.dart';

@riverpod
PushHistoryRepository pushHistoryRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return PushHistoryRepository(dio, baseUrl: '$baseUrl/pushHistory');
}

@RestApi()
abstract class PushHistoryRepository {
  factory PushHistoryRepository(Dio dio, {String baseUrl}) =
      _PushHistoryRepository;

  @GET('/{uid}')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel<List<PushHistoryResponseModel>?>> getHistory({
    @Path('uid') required String uid,
  });

  //읽기 처리
  @PUT('/{seq}')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel> updateHistory({@Path('seq') required int seq});

  //모두 읽기 처리
  @PUT('/all/{uid}')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel> updateAllHistory({@Path('uid') required String uid});
}
