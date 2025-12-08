import '../../places/models/place_ai_analysis_for_recommendation.dart';
import '../../mypage/models/recommendation_scores.dart';

/// 대시보드 추천 API 응답을 표현하는 도메인 모델입니다.
class DashboardRecommendationResponse {
  const DashboardRecommendationResponse({
    this.overallScore,
    this.topPlace,
    this.places = const [],
    this.children = const [],
  });

  final double? overallScore;
  final RecommendationPlace? topPlace;
  final List<RecommendationPlace> places;
  final List<ChildRecommendationItem> children;

  RecommendationPlace? get primaryPlace {
    if (topPlace != null) {
      return topPlace;
    }

    if (places.isEmpty) {
      return null;
    }

    // 전체 목록을 셔플한 후 첫 번째 장소 반환
    final shuffledPlaces = List<RecommendationPlace>.from(places);
    shuffledPlaces.shuffle();
    return shuffledPlaces.first;
  }

  DashboardRecommendationResponse copyWith({
    double? overallScore,
    RecommendationPlace? topPlace,
    List<RecommendationPlace>? places,
    List<ChildRecommendationItem>? children,
  }) {
    return DashboardRecommendationResponse(
      overallScore: overallScore ?? this.overallScore,
      topPlace: topPlace ?? this.topPlace,
      places: places ?? this.places,
      children: children ?? this.children,
    );
  }

  factory DashboardRecommendationResponse.fromJson(Map<String, dynamic> json) {
    final placesJson = json['places'] as List<dynamic>? ?? const [];
    final childrenJson = json['children'] as List<dynamic>? ?? const [];

    return DashboardRecommendationResponse(
      overallScore: (json['overallScore'] as num?)?.toDouble(),
      topPlace: json['topPlace'] != null
          ? RecommendationPlace.fromJson(
              json['topPlace'] as Map<String, dynamic>,
            )
          : null,
      places: placesJson
          .map((e) => RecommendationPlace.fromJson(e as Map<String, dynamic>))
          .toList(),
      children: childrenJson
          .map(
            (e) => ChildRecommendationItem.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'overallScore': overallScore,
      'topPlace': topPlace?.toJson(),
      'places': places.map((e) => e.toJson()).toList(),
      'children': children.map((e) => e.toJson()).toList(),
    };
  }
}

/// 추천 장소 카드에 필요한 최소 정보를 담는 모델입니다.
class RecommendationPlace {
  const RecommendationPlace({
    required this.placeNo,
    required this.placeName,
    required this.placeType,
    required this.shortAddress,
    this.imageUrl,
    required this.distanceKm,
    this.aiAnalysis,
    this.recommendationScores = const RecommendationScores(
      overall: 0,
      perChild: [],
    ),
  });

  final int placeNo;
  final String placeName;
  final int placeType;
  final String shortAddress;
  final String? imageUrl;
  final double distanceKm;
  final PlaceAiAnalysisForRecommendation? aiAnalysis;
  final RecommendationScores recommendationScores;

  RecommendationPlace copyWith({
    int? placeNo,
    String? placeName,
    int? placeType,
    String? shortAddress,
    String? imageUrl,
    double? distanceKm,
    PlaceAiAnalysisForRecommendation? aiAnalysis,
    RecommendationScores? recommendationScores,
  }) {
    return RecommendationPlace(
      placeNo: placeNo ?? this.placeNo,
      placeName: placeName ?? this.placeName,
      placeType: placeType ?? this.placeType,
      shortAddress: shortAddress ?? this.shortAddress,
      imageUrl: imageUrl ?? this.imageUrl,
      distanceKm: distanceKm ?? this.distanceKm,
      aiAnalysis: aiAnalysis ?? this.aiAnalysis,
      recommendationScores: recommendationScores ?? this.recommendationScores,
    );
  }

  factory RecommendationPlace.fromJson(Map<String, dynamic> json) {
    return RecommendationPlace(
      placeNo: json['placeNo'] as int,
      placeName: json['placeName'] as String,
      placeType: json['placeType'] as int,
      shortAddress: json['shortAddress'] as String,
      imageUrl: json['imageUrl'] as String?,
      distanceKm: (json['distanceKm'] as num).toDouble(),
      aiAnalysis: json['aiAnalysis'] == null
          ? null
          : PlaceAiAnalysisForRecommendation.fromJson(
              json['aiAnalysis'] as Map<String, dynamic>,
            ),
      recommendationScores: json['recommendationScores'] == null
          ? const RecommendationScores(overall: 0, perChild: [])
          : RecommendationScores.fromJson(
              json['recommendationScores'] as Map<String, dynamic>,
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'placeNo': placeNo,
      'placeName': placeName,
      'placeType': placeType,
      'shortAddress': shortAddress,
      'imageUrl': imageUrl,
      'distanceKm': distanceKm,
      'aiAnalysis': aiAnalysis?.toJson(),
      'recommendationScores': recommendationScores.toJson(),
    };
  }
}
