import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/providers/global_notifier_provider.dart';
import '../models/push_history/push_history_response_model.dart';
import '../repositories/push_history_reponsitory.dart';
import '../../../core/exceptions/app_exception.dart';

part 'push_history_notifier_provider.g.dart';

@riverpod
class PushHistoryNotifier extends _$PushHistoryNotifier {
  @override
  FutureOr<List<PushHistoryResponseModel>?> build() async {
    // 로그인하지 않은 상태에서는 조회하지 않음
    final global = ref.read(globalNotifierProvider);
    if (global == null) {
      return null;
    }

    // guard로 일관된 에러/로딩 처리
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final history = await _getPushHistory();

      // 알림 화면에 진입할 때 모든 안읽은 알림을 읽음 처리
      await _markAllAsReadWithFutureWait(history);

      return history;
    });
    return state.valueOrNull;
  }

  Future<List<PushHistoryResponseModel>?> _getPushHistory() async {
    debugPrint('push_history_실행됨');
    final global = ref.read(globalNotifierProvider);

    if (global == null) {
      debugPrint('push history 데이터 조회 실패: 사용자 정보가 없습니다.');
      return null;
    }

    final repo = await ref.read(pushHistoryRepositoryProvider);
    final response = await repo.getHistory(uid: global.uid);

    if (!response.isSuccess) {
      debugPrint('push history 데이터 조회 실패: ${response.message}');
      throw AppException(response.message ?? 'Push 기록을 불러오는데 실패했습니다.');
    }

    return response.data;
  }

  Future<void> updateHistory(int seq) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = await ref.read(pushHistoryRepositoryProvider);

      debugPrint('seq: $seq');
      final response = await repo.updateHistory(seq: seq);

      if (!response.isSuccess) {
        debugPrint('push history 업데이트 실패: ${response.message}');
        throw AppException(response.message ?? 'Push 기록 업데이트에 실패했습니다.');
      }

      final currentValue = state.valueOrNull;

      if (currentValue != null) {
        final updatedList = currentValue.map((item) {
          if (item.seq == seq) {
            return item.copyWith(isRead: true);
          }
          return item;
        }).toList();
        return updatedList;
      }
      return null;
    });
  }

  Future<void> updateAllHistory() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = await ref.read(pushHistoryRepositoryProvider);
      final global = ref.read(globalNotifierProvider);

      if (global == null) {
        throw const AppException('사용자 정보가 없습니다.');
      }

      final response = await repo.updateAllHistory(uid: global.uid);

      if (!response.isSuccess) {
        debugPrint('push history 모두 읽기 실패: ${response.message}');
        throw AppException(response.message ?? '모든 Push 기록 업데이트에 실패했습니다.');
      }

      // 삭제 성공 후 빈 리스트 반환
      return <PushHistoryResponseModel>[];
    });
  }

  Future<void> _markAllAsReadWithFutureWait(
    List<PushHistoryResponseModel>? history,
  ) async {
    if (history == null || history.isEmpty) return;

    // 안읽은 알림만 필터링
    final unreadItems = history.where((item) => !item.isRead).toList();
    if (unreadItems.isEmpty) return;

    try {
      final repo = await ref.read(pushHistoryRepositoryProvider);

      // Future.wait를 사용하여 모든 안읽은 알림을 동시에 읽음 처리
      final futures = unreadItems.map(
        (item) => repo.updateHistory(seq: item.seq),
      );
      final responses = await Future.wait(futures);

      // 성공적으로 처리된 알림 수 확인
      final successCount = responses
          .where((response) => response.isSuccess)
          .length;

      if (successCount == unreadItems.length) {
        debugPrint('모든 알림($successCount개)을 읽음 처리했습니다.');
      } else {
        debugPrint('일부 알림 읽음 처리 실패: $successCount/${unreadItems.length}');
      }
    } catch (e) {
      debugPrint('알림 읽음 처리 중 에러 발생: $e');
    }
  }
}
