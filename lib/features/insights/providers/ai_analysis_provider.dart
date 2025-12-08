import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/exceptions/app_exception.dart';
import '../models/ai_analysis.dart';
import '../repositories/ai_analysis/ai_analysis_repository.dart';

part 'ai_analysis_provider.g.dart';

/// 특정 장소의 AI 분석 결과를 가져오는 Provider
@riverpod
Future<PlaceAiAnalysis?> aiAnalysis(Ref ref, {required int placeNo}) async {
  try {
    final repository = ref.watch(aiAnalysisRepositoryProvider);
    debugPrint('AI 분석 데이터 조회 시작 - placeNo: $placeNo');

    final response = await repository.getAiAnalysis(placeNo: placeNo);

    if (!response.isSuccess) {
      debugPrint('AI 분석 데이터 조회 실패: ${response.message}');
      if (response.message?.contains('404') == true) {
        // 404는 데이터가 없다는 의미이므로 null 반환
        debugPrint('AI 분석 데이터 없음 - placeNo: $placeNo');
        return null;
      }
      throw AppException(response.message ?? 'AI 분석 데이터를 불러오는데 실패했습니다.');
    }

    final analysis = response.data;
    debugPrint(
      'AI 분석 데이터 조회 성공 - placeNo: $placeNo, 총점: ${analysis?.totalScore}',
    );
    return analysis;
  } catch (e, st) {
    debugPrint('AI 분석 데이터 조회 중 오류 발생: $e');
    if (e is AppException) {
      rethrow;
    }
    throw AppException('AI 분석 데이터를 불러오는데 실패했습니다', error: e, stackTrace: st);
  }
}

/// 여러 장소의 AI 분석 결과를 관리하는 Notifier
@Riverpod(keepAlive: true)
class AiAnalysisCache extends _$AiAnalysisCache {
  @override
  Map<int, PlaceAiAnalysis?> build() {
    return {};
  }

  /// 특정 장소의 AI 분석 결과를 캐시에서 가져오거나 새로 로드
  Future<PlaceAiAnalysis?> getAnalysis(int placeNo) async {
    try {
      // 캐시에 있으면 반환
      if (state.containsKey(placeNo)) {
        debugPrint('AI 분석 캐시에서 반환 - placeNo: $placeNo');
        return state[placeNo];
      }

      // 캐시에 없으면 API에서 로드
      debugPrint('AI 분석 API에서 로드 - placeNo: $placeNo');
      final repository = ref.read(aiAnalysisRepositoryProvider);
      final response = await repository.getAiAnalysis(placeNo: placeNo);

      if (!response.isSuccess) {
        if (response.message?.contains('404') == true) {
          // 404인 경우 null로 캐시
          state = {...state, placeNo: null};
          return null;
        }
        throw AppException(response.message ?? 'AI 분석 데이터를 불러오는데 실패했습니다.');
      }

      // 캐시에 저장 후 반환
      final analysis = response.data;
      state = {...state, placeNo: analysis};
      debugPrint(
        'AI 분석 캐시 저장 완료 - placeNo: $placeNo, 총점: ${analysis?.totalScore}',
      );
      return analysis;
    } catch (e, st) {
      debugPrint('AI 분석 로드 중 오류 발생: $e');
      if (e is AppException) {
        rethrow;
      }
      throw AppException('AI 분석 데이터를 불러오는데 실패했습니다', error: e, stackTrace: st);
    }
  }

  /// 캐시에서 특정 장소의 데이터 제거
  void removeAnalysis(int placeNo) {
    if (state.containsKey(placeNo)) {
      final newState = Map<int, PlaceAiAnalysis?>.from(state);
      newState.remove(placeNo);
      state = newState;
      debugPrint('AI 분석 캐시에서 제거 - placeNo: $placeNo');
    }
  }

  /// 전체 캐시 클리어
  void clearCache() {
    state = {};
    debugPrint('AI 분석 캐시 전체 클리어');
  }
}

/// 추천 장소 목록을 위한 Provider (AI 분석 결과가 있는 장소들)
@riverpod
Future<List<PlaceAiAnalysis>> aiRecommendations(
  Ref ref, {
  int limit = 10,
}) async {
  try {
    debugPrint('AI 추천 장소 조회 시작 - limit: $limit');

    // 현재는 개별 조회만 지원하므로 빈 리스트 반환
    // 향후 백엔드에서 추천 장소 목록 API가 추가되면 이곳에서 구현
    debugPrint('AI 추천 장소 API 미구현으로 빈 리스트 반환');
    return [];
  } catch (e, st) {
    debugPrint('AI 추천 장소 조회 중 오류 발생: $e');
    throw AppException('AI 추천 장소를 불러오는데 실패했습니다', error: e, stackTrace: st);
  }
}
