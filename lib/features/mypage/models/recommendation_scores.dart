import 'package:freezed_annotation/freezed_annotation.dart';

part 'recommendation_scores.freezed.dart';
part 'recommendation_scores.g.dart';

@freezed
abstract class RecommendationScores with _$RecommendationScores {
  const factory RecommendationScores({
    /// 전체 추천 점수 (0~100, 소수점 1자리)
    required double overall,
    
    /// 아이별 추천 점수 목록
    required List<ChildRecommendationItem> perChild,
  }) = _RecommendationScores;

  factory RecommendationScores.fromJson(Map<String, dynamic> json) => _$RecommendationScoresFromJson(json);
}

@freezed
abstract class ChildRecommendationItem with _$ChildRecommendationItem {
  const factory ChildRecommendationItem({
    /// 아이 ID
    required int childId,
    
    /// 아이 이름
    required String childName,
    
    /// 아바타 URL
    String? avatarUrl,
    
    /// 선택된 아바타
    String? selectedAvatar,
    
    /// 아이별 추천 점수 (0~100)
    required double total,
    
    /// 관심사 일치도 점수 (0~100)
    required double interest,
  }) = _ChildRecommendationItem;

  factory ChildRecommendationItem.fromJson(Map<String, dynamic> json) => _$ChildRecommendationItemFromJson(json);
}