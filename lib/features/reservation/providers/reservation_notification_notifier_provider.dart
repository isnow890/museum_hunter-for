import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/providers/global_notifier_provider.dart';
import '../models/notification_models.dart';
import '../repositories/notification_repository.dart';
import '../../../core/exceptions/app_exception.dart';

part 'reservation_notification_notifier_provider.g.dart';

@riverpod
class ReservationNotificationNotifier
    extends _$ReservationNotificationNotifier {
  @override
  FutureOr<List<FetchNotificationResponse>?> build() {
    return fetchReservationNotification();
  }

  Future<List<FetchNotificationResponse>?>
  fetchReservationNotification() async {
    try {
      final global = ref.watch(globalNotifierProvider);
      if (global == null) return [];

      final response = await ref
          .read(notificationRepositoryProvider)
          .fetchNotification(uid: global.uid);

      if (!response.isSuccess) {
        debugPrint('예약알림목록 조회 실패: \\${response.message}');
        return [];
      }

      final List<FetchNotificationResponse> notifications = response.data ?? [];

      // 오늘 날짜를 yyyyMMdd 형식으로 가져오기
      final now = DateTime.now();
      final todayString =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';

      // 오늘 이후의 알림만 필터링 (날짜 형식은 유지)
      final futureNotifications = notifications.where((item) {
        // alarmDate가 오늘 날짜 이상인 경우만 포함
        return item.alarmDate.compareTo(todayString) >= 0;
      }).toList();

      return futureNotifications;
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('예약알림목록 조회 중 오류 발생', error: e);
    }
  }

  Future<void> deleteReservationNotification({
    required int placeNo,
    required int sectionSeq,
    required String alarmDate,
  }) async {
    final global = ref.watch(globalNotifierProvider);
    if (global == null) {
      throw const AppException('사용자 정보가 없습니다. 다시 로그인해주세요.');
    }

    state = await AsyncValue.guard(() async {
      final response = await ref
          .read(notificationRepositoryProvider)
          .deleteNotification(
            uid: global.uid,
            placeNo: placeNo,
            seq: sectionSeq,
            alarmDate: alarmDate,
          );

      if (!response.isSuccess) {
        throw AppException(response.message ?? '예약 알림 삭제에 실패했습니다.');
      }

      // 성공 안내는 UI 계층에서 필요시 별도 처리
      // 현재 상태에서 해당 항목만 제거
      return state.valueOrNull
          ?.where(
            (item) =>
                !(item.placeNo == placeNo &&
                    item.sectionSeq == sectionSeq &&
                    item.alarmDate == alarmDate),
          )
          .toList();
    });
  }

  Future<void> createReservationNotification({
    required int placeNo,
    required int sectionSeq,
    required String alarmDate,
    int? peopleCount,
  }) async {
    final global = ref.watch(globalNotifierProvider);
    if (global == null) {
      throw const AppException('사용자 정보가 없습니다. 다시 로그인해주세요.');
    }

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final model = CreateNotificationRequest(
        placeNo: placeNo,
        sectionSeq: sectionSeq,
        uid: global.uid,
        alarmDate: alarmDate,
        peopleCount: peopleCount ?? 0,
      );

      final response = await ref
          .read(notificationRepositoryProvider)
          .createNotification(model: model);

      if (!response.isSuccess) {
        throw AppException(response.message ?? '예약 알림 등록에 실패했습니다.');
      }

      ref.invalidateSelf();
      return state.valueOrNull;
    });
  }
}
