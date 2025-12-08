import 'dart:io';

import 'package:dio/dio.dart' as http;
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
// JWT Bearer 인증 비활성화로 불필요
// import 'package:firebase_auth/firebase_auth.dart';
// import '../../features/auth/providers/firebase_auth_notifier_provider.dart';
import '../constants/data.dart';
import '../services/remote_config/remote_config_service.dart';
import '../ui/feedback/feedback_widgets.dart';

part 'dio_provider.g.dart';

/// 일반적인 API 호출을 위한 `Dio` HTTP 클라이언트 인스턴스를 제공하는 프로바이더입니다.
///
/// 이 `Dio` 인스턴스는 요청/응답 로깅, API 키 주입, 오류 처리, 그리고
/// 특정 응답 페이로드 정규화 로직을 포함하는 인터셉터들을 설정합니다.
@riverpod
http.Dio dio(Ref ref) {
  final client = http.Dio(
    http.BaseOptions(
      baseUrl: baseUrl,

      /// 연결 타임아웃 설정 (밀리초 단위)
      connectTimeout: const Duration(milliseconds: CONNECTION_TIME_OUT),

      /// 응답 수신 타임아웃 설정 (밀리초 단위)
      receiveTimeout: const Duration(milliseconds: RECEIVE_TIME_OUT),

      /// 모든 요청에 기본적으로 포함될 헤더 설정
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',

        /// `RemoteConfigService`에서 가져온 API 키를 `x-api-key` 헤더에 주입합니다.
        'x-api-key': RemoteConfigService.instance.apiKey,
      },

      /// HTTP 상태 코드가 500 미만일 경우 성공적인 응답으로 처리합니다.
      /// (500 이상의 서버 오류는 `onError` 인터셉터에서 처리)
      validateStatus: (status) {
        return status != null && status < 500;
      },
    ),
  );

  // SSL 인증서 검증 우회 설정 (개발 환경용)
  if (kDebugMode) {
    (client.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final httpClient = HttpClient();
      httpClient.badCertificateCallback = (cert, host, port) {
        debugPrint(
          '⚠️ [SSL] Bypassing certificate verification for $host:$port',
        );
        return true; // 개발 환경에서 모든 인증서 허용
      };
      return httpClient;
    };
  }

  /// Dio 인터셉터들을 추가합니다.
  /// 인터셉터는 요청이 전송되기 전, 응답을 받기 전, 오류 발생 시 등에 특정 로직을 수행할 수 있습니다.
  client.interceptors.add(
    InterceptorsWrapper(
      /// 요청이 전송되기 전에 호출됩니다.
      onRequest: (options, handler) async {
        final fullUrl = '${options.baseUrl}${options.path}';

        if (kDebugMode) {
          debugPrint('🔵 [Dio][REQ] [${options.method}] $fullUrl');

          // PUT/POST/PATCH 요청의 경우 상세 로깅
          if (options.method == 'PUT' || options.method == 'POST' || options.method == 'PATCH') {
            debugPrint('📦 [Dio][REQ-BODY] ${options.data}');
            debugPrint('📋 [Dio][REQ-HEADERS] ${options.headers}');
          } else {
            debugPrint('📦 [Dio][REQ-DATA] ${options.data}');
          }

          // 쿼리 파라미터가 있는 경우 로깅 추가
          if (options.queryParameters.isNotEmpty) {
            debugPrint('🔍 [Dio][REQ-PARAMS] ${options.queryParameters}');
          }
        }

        // JWT Bearer 인증은 현재 비활성화되어 있습니다.
        // Firebase ID 토큰을 Authorization 헤더에 추가하는 로직은 주석 처리되어 있습니다.
        return handler.next(options);
      },

      /// 응답을 받은 후에 호출됩니다.
      onResponse: (response, handler) {
        final fullUrl =
            '${response.requestOptions.baseUrl}${response.requestOptions.path}';
        if (kDebugMode) {
          debugPrint(
            '🟢 [Dio][RES] [${response.requestOptions.method}] $fullUrl - Status: ${response.statusCode}',
          );
          debugPrint('📥 [Dio][RES-DATA] ${response.data}');
        }

        /// 서버에서 예상치 못한 리스트 형태의 페이로드를 받았을 때,
        /// `ApiResponse`와 유사한 맵 형태로 정규화하는 로직입니다.
        /// 이는 `List<dynamic> is not a subtype of Map<String, dynamic>`와 같은
        /// 타입 캐스팅 오류를 방지하기 위함입니다.
        try {
          final status = response.statusCode ?? 0;
          final data = response.data;

          if (data is List && data.isNotEmpty) {
            final messages = data
                .map(
                  (e) => e is String
                      ? e
                      : (e is Map && e['message'] is String)
                      ? e['message'] as String
                      : e.toString(),
                )
                .join(', ');

            final normalized = <String, dynamic>{
              'isSuccess': status >= 200 && status < 300,
              'message': messages.isNotEmpty
                  ? messages
                  : (status >= 400 ? '요청 실패' : '요청 처리 완료'),
              'data': null,
            };

            if (kDebugMode) {
              debugPrint(
                '🟠 [Dio][RES] Payload normalization applied (List → Map)',
              );
              debugPrint('📝 [Dio][RES-NORMALIZED] $normalized');
            }
            response.data = normalized;
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('⚠️ [Dio][RES] Normalization skipped due to error: $e');
          }
        }

        // 404 Not Found 응답 시 경고 로그를 출력합니다.
        if (response.statusCode == 404) {
          debugPrint('⚠️ [Dio][404] URL not found: $fullUrl');
        }

        return handler.next(response);
      },

      /// 요청 중 오류가 발생했을 때 호출됩니다.
      onError: (error, handler) async {
        final requestUrl =
            '${error.requestOptions.baseUrl}${error.requestOptions.path}';

        if (kDebugMode) {
          debugPrint(
            '🔴 [Dio][ERROR] [${error.requestOptions.method}] $requestUrl\n'
            '📊 Status: ${error.response?.statusCode}\n'
            '📝 Message: ${error.message}\n'
            '📥 Data: ${error.response?.data}',
          );
        }

        /// 네트워크 연결 문제(타임아웃, 연결 오류 등)를 감지하고 처리합니다.
        if (error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.sendTimeout ||
            (error.type == DioExceptionType.connectionError &&
                error.error is SocketException)) {
          debugPrint('🌐 [Dio][NETWORK] Network connection error detected');
          // 네트워크 오류 토스트를 표시하고, 오류를 다음 핸들러로 전달합니다.
          _showNetworkErrorToast();
          return handler.reject(error);
        }

        // JWT Bearer 인증 관련 401 에러 처리 로직은 현재 비활성화되어 있습니다.
        return handler.reject(error);
      },
    ),
  );

  return client;
}

/// 네트워크 오류 발생 시 사용자에게 알리는 토스트를 표시합니다.
void _showNetworkErrorToast() {
  try {
    showToast('네트워크 연결이 원활하지 않습니다.\n잠시 후 다시 시도해주세요.');
  } catch (e) {
    debugPrint('⚠️ [Dio][TOAST] Failed to show toast: $e');
  }
}
