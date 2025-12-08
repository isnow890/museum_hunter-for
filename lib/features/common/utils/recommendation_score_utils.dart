import 'package:flutter/material.dart';

import '../../../core/theme/foundation/app_theme.dart';

/// 추천 점수 등급 (4단계)
enum RecommendationTier {
  best, // 최고 (90점 이상)
  good, // 좋음 (70점 이상)
  average, // 보통 (50점 이상)
  poor, // 별로 (50점 미만)
}

/// 추천 점수 관련 공통 유틸리티 클래스
class RecommendationScoreUtils {
  /// 점수를 기반으로 등급 결정
  static RecommendationTier getTierFromScore(double score) {
    if (score >= 90) return RecommendationTier.best;
    if (score >= 70) return RecommendationTier.good;
    if (score >= 50) return RecommendationTier.average;
    return RecommendationTier.poor;
  }

  /// 등급별 라벨 텍스트
  static String getTierLabel(RecommendationTier tier) {
    switch (tier) {
      case RecommendationTier.best:
        return '최고';
      case RecommendationTier.good:
        return '좋음';
      case RecommendationTier.average:
        return '보통';
      case RecommendationTier.poor:
        return '별로';
    }
  }

  /// 등급별 색상
  static Color getTierColor(AppTheme theme, RecommendationTier tier) {
    switch (tier) {
      case RecommendationTier.best:
        return Colors.green; // 초록
      case RecommendationTier.good:
        return Colors.blue; // 파랑
      case RecommendationTier.average:
        return Colors.orange; // 오렌지
      case RecommendationTier.poor:
        return Colors.red; // 빨강
    }
  }

  /// 아바타 이미지 경로 생성 (점수 기반)
  static String? getAvatarByScore(String baseId, double score, String? gender) {
    final tier = getTierFromScore(score);

    // 보통과 별로는 -3.png 사용
    if (tier == RecommendationTier.average || tier == RecommendationTier.poor) {
      // baseId 또는 gender 정보로 성별 판단
      String genderFolder;
      if (gender != null) {
        genderFolder = gender == 'female' ? 'female' : 'male';
      } else {
        genderFolder = baseId.startsWith('f') ? 'female' : 'male';
      }
      return 'assets/images/children/avatars/$genderFolder/$baseId-3.png';
    }

    // 최고와 좋음은 기존 로직 사용 (AvatarUtils 호출)
    return null; // AvatarUtils.getAvatarByScoreStrict 사용하도록 null 반환
  }

  /// 기본 아바타 경로 (등급별)
  static String getDefaultAvatarByTier(
    RecommendationTier tier, {
    bool isFemale = true,
  }) {
    final gender = isFemale ? 'female' : 'male';
    final baseId = isFemale ? 'f1' : 'm1';

    if (tier == RecommendationTier.average || tier == RecommendationTier.poor) {
      return 'assets/images/children/avatars/$gender/$baseId-3.png';
    }

    return 'assets/images/children/avatars/$gender/$baseId-1.png';
  }
}
