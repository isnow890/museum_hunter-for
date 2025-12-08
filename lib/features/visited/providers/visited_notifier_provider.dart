import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/providers/global_notifier_provider.dart';
import '../data/models/visited_models.dart';
import './visited_places_provider.dart';
import '../../places/repositories/place_repository.dart';
import '../../../core/exceptions/app_exception.dart';

part 'visited_notifier_provider.g.dart';

@Riverpod(keepAlive: true)
class VisitedState extends _$VisitedState {
  @override
  Map<int, bool> build() {
    // 앱 시작 시 자동으로 방문 기록 로드
    _loadVisitedList();
    return {};
  }

  // 방문 기록 리스트를 서버에서 로드하고 상태 초기화
  Future<void> _loadVisitedList() async {
    try {
      final globalNotifier = ref.read(globalNotifierProvider.notifier);
      final global = ref.read(globalNotifierProvider);

      if (!globalNotifier.isLoggedIn || global?.uid == null) {
        return;
      }

      final repo = ref.read(placeRepositoryProvider);
      final response = await repo.getVisited(uid: global!.uid);
      final visitedList = response.data ?? [];

      // 방문한 장소들을 상태에 저장
      final newState = <int, bool>{};
      for (var visited in visitedList) {
        newState[visited.placeNo] = true;
      }
      state = newState;
    } catch (e) {
      // 에러 발생 시 빈 상태로 유지
      debugPrint('방문 기록 로드 오류: $e');
    }
  }

  void setVisited(int placeNo, bool isVisited) {
    // Only update if value actually changed
    if (state[placeNo] == isVisited) return;

    state = {...state, placeNo: isVisited};
  }

  /// 배치로 여러 방문 기록 상태 업데이트
  void setBatchVisited(Map<int, bool> visitedMap) {
    final newState = Map<int, bool>.from(state);
    bool hasChanges = false;

    for (final entry in visitedMap.entries) {
      if (newState[entry.key] != entry.value) {
        newState[entry.key] = entry.value;
        hasChanges = true;
      }
    }

    if (hasChanges) {
      state = newState;
    }
  }

  bool isVisited(int placeNo) {
    return state[placeNo] ?? false;
  }

  // 방문 기록 리스트를 다시 로드
  Future<void> reloadVisitedList() async {
    await _loadVisitedList();
  }
}

@riverpod
FutureOr<void> processVisited(
  Ref ref, {
  required int placeNo,
  required bool isVisited,
  bool? rebuild = false,
}) async {
  final repo = await ref.read(placeRepositoryProvider);
  final globalNotifier = ref.read(globalNotifierProvider.notifier);
  final global = ref.read(globalNotifierProvider);

  if (!globalNotifier.isLoggedIn || global?.uid == null) {
    throw const AppException('사용자 정보가 없습니다.');
  }

  try {
    if (isVisited) {
      await repo.addVisited(
        visitedData: AddVisitedRequest(uid: global!.uid, placeNo: placeNo),
      );
    } else {
      await repo.deleteVisited(uid: global!.uid, placeNo: placeNo);
    }

    // 방문 기록 상태 업데이트 (성공 시에만)
    ref.read(visitedStateProvider.notifier).setVisited(placeNo, isVisited);

    if (rebuild == true) {
      // 필요한 경우 관련 provider들 무효화
      ref.invalidate(visitedListProvider);
      // 방문한 장소 목록도 새로고침하여 flatVisitedPlacesAsyncProvider가 즉시 갱신되도록 함
      final visitedPlacesNotifier = ref.read(visitedPlacesProvider.notifier);
      visitedPlacesNotifier.refresh();
    }
  } catch (e) {
    // 에러 시 상태 복원
    debugPrint('❌ [Visited] 방문 상태 변경 실패: $e');
    rethrow;
  }
}

@riverpod
FutureOr<List<VisitedItemData>> visitedList(Ref ref) async {
  final repo = await ref.read(placeRepositoryProvider);
  final globalNotifier = ref.read(globalNotifierProvider.notifier);
  final global = ref.read(globalNotifierProvider);

  if (!globalNotifier.isLoggedIn || global?.uid == null) {
    return [];
  }

  final response = await repo.getVisited(uid: global!.uid);
  final visitedList = response.data ?? [];

  // 방문 기록 데이터를 배치로 상태 업데이트
  final visitedMap = <int, bool>{
    for (var visited in visitedList) visited.placeNo: true,
  };
  ref.read(visitedStateProvider.notifier).setBatchVisited(visitedMap);

  return visitedList;
}
