import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/providers/global_notifier_provider.dart';
import '../../../core/exceptions/app_exception.dart';
import '../data/models/visited_models.dart';
import '../../places/repositories/place_repository.dart';

part 'visited_places_provider.g.dart';

@Riverpod(keepAlive: true)
class VisitedPlaces extends _$VisitedPlaces {
  @override
  Future<List<VisitedGroupByDate>> build() async {
    return _fetchVisitedDetails();
  }

  Future<List<VisitedGroupByDate>> _fetchVisitedDetails() async {
    // 로그인 상태 확인 - 로그아웃 상태면 빈 리스트 반환
    final globalNotifier = ref.read(globalNotifierProvider.notifier);
    final global = ref.read(globalNotifierProvider);

    if (!globalNotifier.isLoggedIn || global?.uid == null) {
      return <VisitedGroupByDate>[];
    }

    final uid = global!.uid;
    final repo = await ref.read(placeRepositoryProvider);

    final response = await repo.getVisitedDetails(uid: uid);

    if (!response.isSuccess || response.data == null) {
      throw AppException(response.message ?? '방문한 장소 목록을 불러오는데 실패했습니다.');
    }

    return response.data ?? [];
  }

  /// 방문 데이터가 변경되었을 때 새로고침
  Future<void> refresh() async {
    state = await AsyncValue.guard(() => _fetchVisitedDetails());
  }

  /// 방문 기록 추가 후 새로고침
  Future<void> onVisitedAdded(int placeNo) async {
    await refresh();
  }

  /// 방문 기록 삭제 후 새로고침
  Future<void> onVisitedRemoved(int placeNo) async {
    await refresh();
  }

  /// 방문 데이터 초기화 (로그아웃 시 사용)
  void reset() {
    state = const AsyncValue.loading();
    state = const AsyncValue.data(<VisitedGroupByDate>[]);
  }
}
