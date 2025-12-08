import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/constants/data.dart';
import '../../../core/dio/dio_provider.dart';
import '../../../core/models/api_response_model.dart';
import '../models/notification_models.dart';

part 'notification_repository.g.dart';

@riverpod
NotificationRepository notificationRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return NotificationRepository(dio, baseUrl: '$baseUrl/notification');
}

@RestApi()
abstract class NotificationRepository {
  factory NotificationRepository(Dio dio, {String baseUrl}) =
      _NotificationRepository;

  @GET('/notification/{uid}')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel<List<FetchNotificationResponse>?>> fetchNotification({
    @Path('uid') required String uid,
  });

  @POST('/notification')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel> createNotification({
    @Body() required CreateNotificationRequest model,
  });

  @DELETE('/notification/{uid}/{placeNo}/{seq}/{alarmDate}')
  // @Headers({'accessToken': 'true'}) // JWT Bearer 인증 비활성화
  Future<ApiResponseModel> deleteNotification({
    @Path('uid') required String uid,
    @Path('placeNo') required int placeNo,
    @Path('seq') required int seq,
    @Path('alarmDate') required String alarmDate,
  });
}
