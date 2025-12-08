import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../places/repositories/place_repository.dart';
import '../../details/models/details.dart';
import '../../../core/exceptions/app_exception.dart';

part 'reservation_calendar_provider.g.dart';

@riverpod
Future<List<FetchReservationCalendarResponse>> reservationCalendar(
  Ref ref, {
  required int placeNo,
}) async {
  try {
    final repo = ref.read(placeRepositoryProvider);
    final response = await repo.fetchPlaceCalendar(placeNo: placeNo);

    if (!response.isSuccess) {
      debugPrint('예약 캘린더 조회 실패: ${response.message}');
      throw AppException(response.message ?? '예약 캘린더를 불러오는데 실패했습니다.');
    }

    return response.data ?? <FetchReservationCalendarResponse>[];
  } catch (e) {
    debugPrint('예약 캘린더 조회 중 오류 발생: $e');
    rethrow;
  }
}
