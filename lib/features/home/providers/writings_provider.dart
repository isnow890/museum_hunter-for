import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../common/models/common.dart';
import '../repositories/writings_repository.dart';
import '../../../core/exceptions/app_exception.dart';
part 'writings_provider.g.dart';

/// 공지사항/이벤트 등의 글 목록을 제공하는 provider
///
/// keepAlive: true로 설정하여 화면 스크롤 시 재조회되지 않도록 합니다.
@Riverpod(keepAlive: true)
Future<List<WritingsResponse>> writings(
  Ref ref, {
  required String writingType,
}) async {
  try {
    final repository = ref.watch(writingsRepositoryProvider);
    debugPrint('writings 데이터 조회 시작');

    final response = await repository.fetchWritings(writingType);

    if (!response.isSuccess) {
      debugPrint('writings 데이터 조회 실패: ${response.message}');
      throw AppException(response.message ?? 'writings 데이터를 불러오는데 실패했습니다.');
    }

    return response.data ?? [];
  } catch (e) {
    debugPrint('writings 데이터 조회 중 오류 발생: $e');
    rethrow;
  }
}
