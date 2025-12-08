import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/providers/global_notifier_provider.dart';
import '../../places/repositories/place_repository.dart';
import '../../details/models/details.dart';
import '../../../core/exceptions/app_exception.dart';

part 'place_reservation_status_provider.g.dart';

@riverpod
Future<List<FetchReservationStatusResponse>> placeReservationStatus(
  Ref ref, {
  required int placeNo,
  required DateTime date,
}) async {
  try {
    final repo = ref.read(placeRepositoryProvider);
    final global = ref.read(globalNotifierProvider);

    final formattedDate =
        "${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}";
    final response = await repo.fetchPlaceStatus(
      uid: global?.uid,
      placeNo: placeNo,
      date: formattedDate,
    );

    if (!response.isSuccess) {
      debugPrint('예약 상태 조회 실패: ${response.message}');
      throw AppException(response.message ?? '예약 상태를 불러오는데 실패했습니다.');
    }

    return response.data ?? <FetchReservationStatusResponse>[];
  } catch (e) {
    debugPrint('예약 상태 조회 중 오류 발생: $e');
    rethrow;
  }
}
