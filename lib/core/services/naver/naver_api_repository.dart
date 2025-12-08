import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter/foundation.dart';

import '../../constants/data.dart';
import '../../exceptions/app_exception.dart';
import 'naver_models.dart';
import '../remote_config/remote_config_service.dart';

part 'naver_api_repository.g.dart';

@riverpod
NaverAPiRepository<NaverBlogRequestModel, NaverBlogResponseItemModel>
naverBlogRepository(Ref ref) {
  const String baseUrl = NAVER_BLOG_API_URL;

  final repository =
      NaverAPiRepository<NaverBlogRequestModel, NaverBlogResponseItemModel>(
        baseUrl: baseUrl,
        fromJson: NaverBlogResponseItemModel.fromJson,
      );
  return repository;
}

class NaverAPiRepository<
  TReq extends NaverApiBaseModel,
  TRes extends NaverApiBaseModel
> {
  final String baseUrl;
  final TRes Function(Map<String, dynamic>) fromJson;

  NaverAPiRepository({required this.baseUrl, required this.fromJson});

  Future<List<TRes>> getNaverData({required TReq model}) async {
    try {
      final Dio dio = Dio();
      dio.options = BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(milliseconds: CONNECTION_TIME_OUT),
        receiveTimeout: const Duration(milliseconds: RECEIVE_TIME_OUT),
      );

      // 환경 변수 검증
      final clientId = RemoteConfigService.instance.naverClientId;
      final clientSecret = RemoteConfigService.instance.naverClientSecret;

      final queryParameters = model.toJson();
      final resp = await dio.get(
        baseUrl,
        queryParameters: queryParameters,
        options: Options(
          headers: {
            'X-Naver-Client-Id': clientId,
            'X-Naver-Client-Secret': clientSecret,
          },
        ),
      );

      if (resp.statusCode != 200) {
        throw AppException('네이버 블로그 검색에 실패했습니다', error: resp.statusMessage);
      }

      if (!resp.data.containsKey('items')) {
        throw const AppException('네이버 API 응답 형식이 올바르지 않습니다.');
      }

      final items = resp.data['items'] as List<dynamic>;
      if (items.isEmpty) {
        debugPrint('네이버 API 검색 결과가 없습니다.');
      }

      return items.map((item) => fromJson(item as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      debugPrint('네이버 API 호출 중 오류 발생: ${e.message}');
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw const AppException('네이버 API 서버 응답 시간 초과');
      } else if (e.type == DioExceptionType.connectionError) {
        throw const AppException('네트워크 연결을 확인해주세요.');
      }
      throw AppException('네이버 API 호출 중 오류가 발생했습니다', error: e.message);
    } catch (e) {
      debugPrint('예상치 못한 오류 발생: $e');
      throw const AppException('네이버 API 처리 중 오류가 발생했습니다.');
    }
  }
}
