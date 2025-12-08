import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../popular/data/models/library_popular_models.dart';
import '../../popular/data/repositories/library_popular_repository.dart';

part 'library_info_provider.g.dart';

/// 도서관 통합정보 Provider
///
/// 도서관의 실시간 통합 정보를 제공합니다:
/// - 기본 정보 (이름, 주소, 연락처, 홈페이지, 운영시간, 휴관일)
/// - 단행본 수
/// - 시간대별/요일별 대출 통계
/// - 신착 도서 목록
@riverpod
Future<LibraryInfoModel?> libraryInfo(
  Ref ref,
  String libCode,
) async {
  final apiRepository = ref.watch(libraryPopularApiRepositoryProvider);

  try {
    final response = await apiRepository.getLibraryInfo(libCode: libCode);
    return response.data;
  } catch (e) {
    // 에러 발생 시 null 반환 (UI에서 "정보를 불러올 수 없습니다" 메시지 표시)
    return null;
  }
}
