import 'package:freezed_annotation/freezed_annotation.dart';

import '../../mypage/models/recommendation_scores.dart';

part 'ai_analysis.freezed.dart';
part 'ai_analysis.g.dart';

// ========== Entity 모델들 ==========

/// AI 분석 결과를 담는 엔티티 모델입니다.
///
/// 데이터베이스의 PlaceAiAnalysis 테이블과 직접적으로 매핑될 수 있는 필드들을 포함합니다.
/// 점수 근거 텍스트는 파이프라인 구분자(|)로 연결된 문자열로 저장됩니다.
@freezed
abstract class PlaceAiAnalysis with _$PlaceAiAnalysis {
  /// `PlaceAiAnalysis` 엔티티의 팩토리 생성자입니다.
  const factory PlaceAiAnalysis({
    /// 장소의 고유 번호
    required int placeNo,

    /// 접근성 점수 (1.0 ~ 5.0)
    required double accessibilityScore,

    /// 접근성 점수 근거 (문자열 배열)
    required List<String> accessibilityReason,

    /// 교육 다양성 점수 (1.0 ~ 5.0)
    required double educationalScore,

    /// 교육 다양성 점수 근거 (문자열 배열)
    required List<String> educationalReason,

    /// 경제성 점수 (1.0 ~ 5.0)
    required double affordabilityScore,

    /// 경제성 점수 근거 (문자열 배열)
    required List<String> affordabilityReason,

    /// 인기도/만족도 점수 (1.0 ~ 5.0)
    required double popularityScore,

    /// 인기도/만족도 점수 근거 (문자열 배열)
    required List<String> popularityReason,

    /// 시설 품질 점수 (1.0 ~ 5.0)
    required double facilityScore,

    /// 시설 품질 점수 근거 (문자열 배열)
    required List<String> facilityReason,

    /// 총합 점수 (1.0 ~ 5.0)
    required double totalScore,

    /// 추천 최소 연령
    required int recommendedAgeFrom,

    /// 추천 최대 연령
    required int recommendedAgeTo,

    /// 장소의 고유 특징 설명 (문자열 배열)
    required List<String> uniqueFeatures,

    /// 해시태그 (문자열 배열)
    required List<String> hashTags,

    /// 방문 팁 (문자열 배열)
    required List<String> visitingTips,

    /// 추천 아이 성향 (문자열 배열)
    required List<String> targetChildren,

    /// 한 줄 요약
    required String oneWord,

    /// 접근성 신뢰도 점수 (0 ~ 100)
    required int accessibilityReliabilityScore,

    /// 교육 다양성 신뢰도 점수 (0 ~ 100)
    required int educationalReliabilityScore,

    /// 경제성 신뢰도 점수 (0 ~ 100)
    required int affordabilityReliabilityScore,

    /// 인기도 신뢰도 점수 (0 ~ 100)
    required int popularityReliabilityScore,

    /// 시설 신뢰도 점수 (0 ~ 100)
    required int facilityReliabilityScore,

    /// AI 분석 신뢰도 점수 (0 ~ 100) - 백엔드 컬럼 키: aiReliabilityScore
    required int aiReliabilityScore,

    // 관심사별 점수 (0.0~10.0) - 2025-09-09 추가
    /// 공룡 관심사 점수
    double? interestDinosaur,

    /// 우주/천문 관심사 점수
    double? interestSpace,

    /// 동물/동물원 관심사 점수
    double? interestAnimals,

    /// 바다/수족관 관심사 점수
    double? interestMarine,

    /// 미술/전시 관심사 점수
    double? interestArt,

    /// 만들기/공예 관심사 점수
    double? interestCrafts,

    /// 역사/문화재 관심사 점수
    double? interestHistory,

    /// 실험/과학 관심사 점수
    double? interestScience,

    /// 운동/체험활동 관심사 점수
    double? interestSports,

    /// 유효성 여부
    required bool isValid,

    /// 생성 일시
    required DateTime createdAt,

    /// 마지막 업데이트 일시
    required DateTime updatedAt,
  }) = _PlaceAiAnalysis;

  /// JSON 맵으로부터 `PlaceAiAnalysis` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory PlaceAiAnalysis.fromJson(Map<String, dynamic> json) =>
      _$PlaceAiAnalysisFromJson(json);
}

// ========== Helper 모델들 ==========

/// 5축 점수를 표시하기 위한 헬퍼 모델입니다.
@freezed
abstract class FiveAxisScores with _$FiveAxisScores {
  /// `FiveAxisScores`의 팩토리 생성자입니다.
  const factory FiveAxisScores({
    /// 접근성 점수
    required double accessibility,

    /// 교육 다양성 점수
    required double educational,

    /// 경제성 점수
    required double affordability,

    /// 인기도/만족도 점수
    required double popularity,

    /// 시설 품질 점수
    required double facility,
  }) = _FiveAxisScores;

  /// `PlaceAiAnalysis`에서 5축 점수만 추출하는 팩토리 생성자입니다.
  factory FiveAxisScores.fromAnalysis(PlaceAiAnalysis analysis) {
    return FiveAxisScores(
      accessibility: analysis.accessibilityScore,
      educational: analysis.educationalScore,
      affordability: analysis.affordabilityScore,
      popularity: analysis.popularityScore,
      facility: analysis.facilityScore,
    );
  }

  /// JSON 맵으로부터 `FiveAxisScores` 인스턴스를 생성하는 팩토리 생성자입니다.
  factory FiveAxisScores.fromJson(Map<String, dynamic> json) =>
      _$FiveAxisScoresFromJson(json);
}

/// 점수를 상대적 등급으로 변환하는 헬퍼 클래스입니다.
class ScoreLevel {
  /// 점수를 상대적 등급 문자열로 변환합니다.
  ///
  /// - 4.5 이상: "훌륭함"
  /// - 4.0 이상: "우수함"
  /// - 3.5 이상: "양호함"
  /// - 3.0 이상: "보통"
  /// - 3.0 미만: "개선 필요"
  static String fromScore(double score) {
    if (score >= 4.5) return '훌륭함';
    if (score >= 4.0) return '우수함';
    if (score >= 3.5) return '양호함';
    if (score >= 3.0) return '보통';
    return '개선 필요';
  }

  /// 신뢰도 점수를 등급으로 변환합니다.
  ///
  /// - 90 이상: "매우 높음"
  /// - 80 이상: "높음"
  /// - 70 이상: "보통"
  /// - 60 이상: "낮음"
  /// - 60 미만: "매우 낮음"
  static String fromReliability(int score) {
    if (score >= 90) return '매우 높음';
    if (score >= 80) return '높음';
    if (score >= 70) return '보통';
    if (score >= 60) return '낮음';
    return '매우 낮음';
  }
}

// ========== Extension Methods ==========

extension PlaceAiAnalysisExtension on PlaceAiAnalysis {
  /// 5축 점수 객체를 반환합니다.
  FiveAxisScores get fiveAxisScores => FiveAxisScores.fromAnalysis(this);

  /// 총합 점수의 상대적 등급을 반환합니다.
  String get totalScoreLevel => ScoreLevel.fromScore(totalScore);

  /// 신뢰도 점수의 등급을 반환합니다.
  String get reliabilityLevel => ScoreLevel.fromReliability(aiReliabilityScore);

  /// 전체 신뢰도 점수 (5개 영역 평균)
  double get averageReliabilityScore =>
      (accessibilityReliabilityScore +
          educationalReliabilityScore +
          affordabilityReliabilityScore +
          popularityReliabilityScore +
          facilityReliabilityScore) /
      5.0;
}

// ========== API Response 모델들 ==========

/// AI 분석 결과와 개인화 추천 점수를 함께 담는 새로운 API 응답 모델
///
/// 새로운 API 응답 구조: { isSuccess, message, data: PlaceAiAnalysisWithRecommendation }
@freezed
abstract class PlaceAiAnalysisWithRecommendation
    with _$PlaceAiAnalysisWithRecommendation {
  const factory PlaceAiAnalysisWithRecommendation({
    /// AI 분석 데이터
    required PlaceAiAnalysis aiAnalysis,

    /// 개인화 추천 점수 (uid 제공시에만 포함)
    RecommendationScores? recommendationScores,
  }) = _PlaceAiAnalysisWithRecommendation;

  factory PlaceAiAnalysisWithRecommendation.fromJson(
    Map<String, dynamic> json,
  ) => _$PlaceAiAnalysisWithRecommendationFromJson(json);
}
