import '../../places/models/place_ai_analysis_for_recommendation.dart';
import '../../insights/models/ai_analysis.dart';
import '../../mypage/models/child_profile.dart';
import '../../mypage/models/recommendation_scores.dart';

/// 프론트엔드에서 추천 점수를 계산하는 서비스
///
/// 백엔드에서 제공하는 AI 분석 데이터와 자녀 정보를 기반으로
/// 개인화된 추천 점수를 실시간으로 계산합니다.
class RecommendationCalculationService {
  /// PlaceAiAnalysis를 PlaceAiAnalysisForRecommendation으로 변환
  static PlaceAiAnalysisForRecommendation _convertToRecommendationAnalysis(
    PlaceAiAnalysis analysis,
  ) {
    return PlaceAiAnalysisForRecommendation(
      placeNo: analysis.placeNo,
      accessibilityScore: analysis.accessibilityScore,
      educationalScore: analysis.educationalScore,
      affordabilityScore: analysis.affordabilityScore,
      popularityScore: analysis.popularityScore,
      facilityScore: analysis.facilityScore,
      totalScore: analysis.totalScore,
      recommendedAgeFrom: analysis.recommendedAgeFrom,
      recommendedAgeTo: analysis.recommendedAgeTo,
      oneWord: analysis.oneWord,
      hashTags: analysis.hashTags,
      interestDinosaur: analysis.interestDinosaur ?? 0.0,
      interestSpace: analysis.interestSpace ?? 0.0,
      interestAnimals: analysis.interestAnimals ?? 0.0,
      interestMarine: analysis.interestMarine ?? 0.0,
      interestArt: analysis.interestArt ?? 0.0,
      interestCrafts: analysis.interestCrafts ?? 0.0,
      interestHistory: analysis.interestHistory ?? 0.0,
      interestScience: analysis.interestScience ?? 0.0,
      interestSports: analysis.interestSports ?? 0.0,
      isValid: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// 단일 자녀에 대한 추천 점수 계산 (100점 만점)
  ///
  /// 총 추천 점수 = 나이 적합성(25점) + 관심사 일치도(65점) + 장소 품질(10점)
  static double calculateRecommendationScore(
    ChildProfile child,
    PlaceAiAnalysisForRecommendation aiAnalysis,
  ) {
    final ageScore = _calculateAgeScore(child.age ?? 0, aiAnalysis);
    final interestScore = _calculateInterestScore(child, aiAnalysis);
    final qualityScore = _calculateQualityScore(aiAnalysis.totalScore);

    return _roundToOneDecimal(
      ageScore + interestScore + qualityScore,
    );
  }

  /// 여러 자녀에 대한 종합 추천 결과 계산 (PlaceAiAnalysis 버전)
  static RecommendationScores calculatePlaceRecommendationFromAnalysis(
    List<ChildProfile> children,
    PlaceAiAnalysis aiAnalysis,
  ) {
    final recommendationAnalysis = _convertToRecommendationAnalysis(aiAnalysis);
    return calculatePlaceRecommendation(children, recommendationAnalysis);
  }

  /// 여러 자녀에 대한 종합 추천 결과 계산
  static RecommendationScores calculatePlaceRecommendation(
    List<ChildProfile> children,
    PlaceAiAnalysisForRecommendation aiAnalysis,
  ) {
    if (children.isEmpty) {
      return const RecommendationScores(overall: 0.0, perChild: []);
    }

    final perChild = children.map((child) {
      final total = calculateRecommendationScore(child, aiAnalysis);
      final interestScore = _getDetailedInterestScore(child, aiAnalysis);

      return ChildRecommendationItem(
        childId: child.id ?? 0,
        childName: child.name,
        avatarUrl: child.avatarUrl,
        selectedAvatar: child.selectedAvatar,
        total: total,
        interest: interestScore,
      );
    }).toList();

    final overall = perChild.isNotEmpty
        ? perChild.map((e) => e.total).reduce((a, b) => a + b) / perChild.length
        : 0.0;

    return RecommendationScores(
      overall: _roundToOneDecimal(overall),
      perChild: perChild,
    );
  }

  /// 나이 적합성 점수 계산 (25점 만점)
  static double _calculateAgeScore(
    int childAge,
    PlaceAiAnalysisForRecommendation aiAnalysis,
  ) {
    final ageFrom = aiAnalysis.recommendedAgeFrom ?? 0;
    final ageTo = aiAnalysis.recommendedAgeTo ?? 0;

    // 추천 연령 정보가 없는 경우
    if (ageFrom == 0 || ageTo == 0) {
      return 25 * 0.8; // 20점 (기본값)
    }

    // 추천 연령 범위 내
    if (ageFrom > 0 && ageTo > 0 && childAge >= ageFrom && childAge <= ageTo) {
      return 25.0; // 25점 (만점)
    }

    // 추천 연령보다 어린 경우
    if (ageFrom > 0 && childAge < ageFrom) {
      final diff = ageFrom - childAge;
      final multiplier = diff <= 2
          ? 0.7
          : diff <= 4
          ? 0.5
          : 0.3;
      return 25 * multiplier;
    }

    // 추천 연령보다 많은 경우
    if (ageTo > 0 && childAge > ageTo) {
      final diff = childAge - ageTo;
      final multiplier = diff <= 3
          ? 0.8
          : diff <= 6
          ? 0.6
          : 0.4;
      return 25 * multiplier;
    }

    // 기본값 (알 수 없는 경우)
    return 25 * 0.8; // 20점
  }

  /// 관심사 일치도 점수 계산 (65점 만점) - 새로운 점수 시스템
  static double _calculateInterestScore(
    ChildProfile child,
    PlaceAiAnalysisForRecommendation aiAnalysis,
  ) {
    // 아이의 관심사 점수들
    final childInterests = <String, double>{
      'dinosaur': child.interestDinosaur,
      'space': child.interestSpace,
      'animals': child.interestAnimals,
      'marine': child.interestMarine,
      'art': child.interestArt,
      'crafts': child.interestCrafts,
      'history': child.interestHistory,
      'science': child.interestScience,
      'sports': child.interestSports,
    };

    // 장소의 관심사별 점수 매핑
    final placeInterests = <String, double>{
      'dinosaur': aiAnalysis.interestDinosaur,
      'space': aiAnalysis.interestSpace,
      'animals': aiAnalysis.interestAnimals,
      'marine': aiAnalysis.interestMarine,
      'art': aiAnalysis.interestArt,
      'crafts': aiAnalysis.interestCrafts,
      'history': aiAnalysis.interestHistory,
      'science': aiAnalysis.interestScience,
      'sports': aiAnalysis.interestSports,
    };

    // 개선된 관심사 일치도 계산
    double bestMatchScore = 0;
    double totalWeightedScore = 0;
    double totalWeight = 0;

    for (final category in childInterests.keys) {
      final childScore = childInterests[category] ?? 0.0;
      final placeScore = placeInterests[category] ?? 0.0;

      if (childScore > 0.0) {
        // 관심사별 매치 점수: (아이 관심도/10) * (장소 점수)
        // 장소 점수는 0-10 범위를 유지하여 최대값 확보
        final matchScore = (childScore / 10.0) * placeScore;

        // 최고 매치 점수 추적 (최고 관심사 우선)
        if (matchScore > bestMatchScore) {
          bestMatchScore = matchScore;
        }

        // 가중 평균용 누적
        totalWeightedScore += matchScore * (childScore / 10.0);
        totalWeight += (childScore / 10.0);
      }
    }

    if (totalWeight == 0) {
      return 65 * 0.5; // 32.5점 (기본값)
    }

    // 최고 매치 점수(85%)와 가중 평균(15%)을 결합하여 최고 관심사를 더 강하게 반영
    final averageScore = totalWeightedScore / totalWeight;
    final finalScore = (bestMatchScore * 0.85) + (averageScore * 0.15);

    // 65점 만점으로 스케일링 (10점 기준이므로 6.5배)
    return (finalScore * 6.5).clamp(0.0, 65.0);
  }



  /// 장소 품질 점수 계산 (10점 만점)
  static double _calculateQualityScore(double? totalScore) {
    if (totalScore == null) {
      return 10 * 0.5; // 5점 (기본값)
    }

    // 5점 만점을 1.0으로 정규화 (상한선 5점 적용)
    final normalizedRating = (totalScore / 5.0).clamp(0.0, 1.0);
    return 10 * normalizedRating;
  }

  /// 아이의 관심사별 상세 점수 반환 (0-10 범위) - 새로운 점수 시스템
  static double _getDetailedInterestScore(
    ChildProfile child,
    PlaceAiAnalysisForRecommendation aiAnalysis,
  ) {
    // 아이의 관심사 점수들
    final childInterests = <String, double>{
      'dinosaur': child.interestDinosaur,
      'space': child.interestSpace,
      'animals': child.interestAnimals,
      'marine': child.interestMarine,
      'art': child.interestArt,
      'crafts': child.interestCrafts,
      'history': child.interestHistory,
      'science': child.interestScience,
      'sports': child.interestSports,
    };

    // 장소의 관심사별 점수 매핑
    final placeInterests = <String, double>{
      'dinosaur': aiAnalysis.interestDinosaur,
      'space': aiAnalysis.interestSpace,
      'animals': aiAnalysis.interestAnimals,
      'marine': aiAnalysis.interestMarine,
      'art': aiAnalysis.interestArt,
      'crafts': aiAnalysis.interestCrafts,
      'history': aiAnalysis.interestHistory,
      'science': aiAnalysis.interestScience,
      'sports': aiAnalysis.interestSports,
    };

    // 가중 평균으로 상세 점수 계산
    double weightedScore = 0;
    double totalWeight = 0;

    for (final category in childInterests.keys) {
      final childScore = childInterests[category] ?? 0.0;
      final placeScore = placeInterests[category] ?? 0.0;

      if (childScore > 0.0) {
        weightedScore += (childScore / 10.0) * placeScore;
        totalWeight += (childScore / 10.0);
      }
    }

    return totalWeight > 0 ? weightedScore / totalWeight : 0.0;
  }

  /// 소수점 첫째 자리로 반올림
  static double _roundToOneDecimal(double value) {
    return (value * 10).round() / 10.0;
  }
}
