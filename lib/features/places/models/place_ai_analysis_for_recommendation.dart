import 'package:freezed_annotation/freezed_annotation.dart';

part 'place_ai_analysis_for_recommendation.freezed.dart';
part 'place_ai_analysis_for_recommendation.g.dart';

/// 프론트엔드 추천 계산용 최적화된 AI 분석 DTO
@freezed
abstract class PlaceAiAnalysisForRecommendation
    with _$PlaceAiAnalysisForRecommendation {
  const factory PlaceAiAnalysisForRecommendation({
    required int placeNo,

    /// 5축 평가 점수 (0.0~5.0)
    required double accessibilityScore,
    required double educationalScore,
    required double affordabilityScore,
    required double popularityScore,
    required double facilityScore,

    /// 총점 (0.0~5.0)
    double? totalScore,

    /// 추천 연령대
    int? recommendedAgeFrom,
    int? recommendedAgeTo,

    /// 한줄평
    String? oneWord,

    /// 해시태그 목록
    List<String>? hashTags,

    /// 관심사별 점수 (0.0~10.0)
    @Default(0.0) double interestDinosaur,
    @Default(0.0) double interestSpace,
    @Default(0.0) double interestAnimals,
    @Default(0.0) double interestMarine,
    @Default(0.0) double interestArt,
    @Default(0.0) double interestCrafts,
    @Default(0.0) double interestHistory,
    @Default(0.0) double interestScience,
    @Default(0.0) double interestSports,

    /// 데이터 유효성
    @Default(true) bool isValid,

    /// 생성/수정 시간
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _PlaceAiAnalysisForRecommendation;

  factory PlaceAiAnalysisForRecommendation.fromJson(
    Map<String, dynamic> json,
  ) => _$PlaceAiAnalysisForRecommendationFromJson(json);
}
