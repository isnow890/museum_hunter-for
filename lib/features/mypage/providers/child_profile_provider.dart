import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../repositories/child_profile_repository.dart';
import '../models/child_profile.dart';

part 'child_profile_provider.g.dart';

/// 자녀 목록을 관리하는 Notifier
/// 로그인 시 바로 주입되며, CRUD 시에만 API 호출 후 즉시 상태 업데이트
@Riverpod(keepAlive: true)
class ChildProfileNotifier extends _$ChildProfileNotifier {
  @override
  List<ChildProfile> build() {
    return [];
  }

  /// 로그인 시 children 데이터 주입
  void setChildren(List<ChildProfile> children) {
    state = children;
    debugPrint('✅ [ChildProfile] 자녀 정보 주입 완료: ${children.length}명');
  }

  /// 자녀 일괄 등록/교체
  Future<int?> bulkCreateChildren(
    String uid,
    List<ChildCreateDto> children,
  ) async {
    try {
      final repository = ref.read(childProfileRepositoryProvider);
      final request = ChildrenBulkRequest(uid: uid, children: children);
      final response = await repository.bulkCreateChildren(request);

      // 성공 후 즉시 목록 다시 조회하여 상태 업데이트
      final updatedResponse = await repository.getChildren(uid);
      state = updatedResponse.data ?? [];

      debugPrint('✅ [ChildProfile] 자녀 일괄 등록 완료: ${response.data?.count}명');
      return response.data?.count;
    } catch (e) {
      // 에러는 repository에서 처리되어 전역 observer가 처리
      rethrow;
    }
  }

  /// 자녀 개별 추가
  Future<ChildProfile?> createChild(ChildCreateDto childCreateDto) async {
    try {
      final repository = ref.read(childProfileRepositoryProvider);
      final response = await repository.createChild(childCreateDto);

      // 성공 후 즉시 로컬 상태에 추가
      if (response.data != null) {
        state = [...state, response.data!];
        debugPrint('✅ [ChildProfile] 자녀 추가 완료: ${response.data!.name}');
      }

      return response.data;
    } catch (e) {
      // 에러는 repository에서 처리되어 전역 observer가 처리
      rethrow;
    }
  }

  /// 자녀 개별 수정
  Future<ChildProfile?> updateChild(
    int childId,
    ChildUpdateDto childUpdateDto,
    String uid,
  ) async {
    try {
      final repository = ref.read(childProfileRepositoryProvider);
      final response = await repository.updateChild(childId, childUpdateDto);

      // 성공 후 즉시 로컬 상태 업데이트
      if (response.data != null) {
        state = state.map((child) {
          return child.id == childId ? response.data! : child;
        }).toList();
        debugPrint('✅ [ChildProfile] 자녀 수정 완료: ${response.data!.name}');
      }

      return response.data;
    } catch (e) {
      // 에러는 repository에서 처리되어 전역 observer가 처리
      rethrow;
    }
  }

  /// 자녀 개별 삭제
  Future<void> deleteChild(int childId, String uid) async {
    try {
      final repository = ref.read(childProfileRepositoryProvider);
      await repository.deleteChild(childId);

      // 성공 후 즉시 로컬 상태에서 제거
      state = state.where((child) => child.id != childId).toList();
      debugPrint('✅ [ChildProfile] 자녀 삭제 완료: ID $childId');
    } catch (e) {
      // 에러는 repository에서 처리되어 전역 observer가 처리
      rethrow;
    }
  }

  /// 로컬 상태 초기화 (로그아웃 시 등)
  void reset() {
    state = [];
    debugPrint('✅ [ChildProfile] 자녀 정보 초기화');
  }
}
