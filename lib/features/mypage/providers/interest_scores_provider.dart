import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/interest_scores.dart';

part 'interest_scores_provider.g.dart';

/// 관심사 점수 상태 관리 Notifier
@riverpod
class InterestScoresNotifier extends _$InterestScoresNotifier {
  @override
  InterestScores build() {
    return const InterestScores();
  }

  /// 특정 관심사 점수 업데이트
  void updateInterest(String category, double score) {
    state = state.updateScore(category, score);
  }

  /// 모든 관심사 점수 초기화
  void reset() {
    state = const InterestScores();
  }

  /// 기존 점수로 초기화 (편집 모드)
  void initialize(InterestScores scores) {
    state = scores;
  }
}
