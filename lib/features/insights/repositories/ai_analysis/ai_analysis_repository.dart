import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/data.dart';
import '../../../../core/dio/dio_provider.dart';
import '../../../../core/models/api_response_model.dart';
import '../../../insights/models/ai_analysis.dart';

part 'ai_analysis_repository.g.dart';

@riverpod
AiAnalysisRepository aiAnalysisRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return AiAnalysisRepository(dio, baseUrl: '$baseUrl/ai');
}

@RestApi()
abstract class AiAnalysisRepository {
  factory AiAnalysisRepository(Dio dio, {String baseUrl}) =
      _AiAnalysisRepository;

  /// 장소의 AI 분석 결과를 조회합니다.
  ///
  /// 성공시 200 OK와 함께 AI 분석 데이터를 반환하고,
  /// 데이터가 없을 경우 404 Not Found를 반환합니다.
  @GET('/{placeNo}')
  Future<ApiResponseModel<PlaceAiAnalysis?>> getAiAnalysis({
    @Path('placeNo') required int placeNo,
  });
}
