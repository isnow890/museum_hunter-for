import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/data.dart';
import '../../../core/models/api_response_model.dart';
import '../../../core/dio/dio_provider.dart';
import '../models/auth.dart';
import 'package:dio/dio.dart' hide Headers;

part 'auth_repository.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return AuthRepository(dio, baseUrl: '$baseUrl/users');
}

@RestApi()
abstract class AuthRepository {
  factory AuthRepository(Dio dio, {String baseUrl}) = _AuthRepository;

  /// 새로운 사용자를 생성합니다.
  ///
  /// [model] 사용자 생성 정보
  /// Status Code 201: 사용자가 성공적으로 생성됨
  @POST('')
  Future<ApiResponseModel<LoginResponse>> socialLogin({
    @Body() required CreateUserRequest model,
  });

  /// 사용자 정보를 업데이트합니다.
  ///
  /// [model] 업데이트할 사용자 정보
  /// [uid] 사용자 ID
  @PUT('/{id}')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel<User>> updateUser({
    @Body() required UpdateUserRequest model,
    @Path('id') required String uid,
  });

  /// 사용자의 FCM 디바이스 토큰을 업데이트합니다.
  ///
  /// [deviceToken] 새로운 FCM 디바이스 토큰
  /// [uid] 사용자 ID
  @PUT('/{id}/device-token')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel> updateDeviceToken({
    @Body() required UpdateDeviceTokenRequest model,
    @Path('id') required String uid,
  });

  /// 사용자의 알림 설정을 업데이트합니다.
  ///
  /// [model] 업데이트할 알림 설정 정보
  /// [uid] 사용자 ID
  @PUT('/{id}/notification-settings')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel<UserUpdateResponse>> updateNotificationSettings({
    @Body() required UpdateNotificationSettingsRequest model,
    @Path('id') required String uid,
  });

  /// 사용자를 삭제합니다.
  ///
  /// [uid] 삭제할 사용자 ID
  @DELETE('/{id}')
  // @Headers({'accessToken': 'true'})  // JWT Bearer 인증 비활성화
  Future<ApiResponseModel> deleteUser({@Path('id') required String uid});

  /// 사용자 정보를 조회합니다.
  ///
  /// [uid] 조회할 사용자 ID
  @GET('/{id}')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel<User>> getUser({@Path('id') required String uid});
}
