/// 자녀 관심사 관련 유틸리티 함수들
import 'package:flutter/material.dart';
import '../../../core/theme/foundation/app_theme.dart';

/// 관심사 이미지 경로를 반환하는 함수
String getInterestImagePath(String interestKey) {
  return 'assets/images/children/interests/$interestKey.png';
}

/// 관심사 표시 이름을 반환하는 함수
String getInterestDisplayName(String interestKey) {
  switch (interestKey) {
    case 'dinosaur':
      return '공룡';
    case 'space':
      return '우주';
    case 'animals':
      return '동물';
    case 'marine':
      return '바다생물';
    case 'art':
      return '미술';
    case 'crafts':
      return '만들기';
    case 'history':
      return '역사';
    case 'science':
      return '과학';
    case 'sports':
      return '스포츠';
    default:
      return '기타';
  }
}

/// 관심사 정보 클래스
class InterestInfo {
  final String key;
  final String label;
  final String imagePath;

  const InterestInfo({
    required this.key,
    required this.label,
    required this.imagePath,
  });
}

/// 지원되는 모든 관심사 목록
List<InterestInfo> get allInterests => [
  InterestInfo(
    key: 'dinosaur',
    label: '공룡',
    imagePath: getInterestImagePath('dinosaur'),
  ),
  InterestInfo(
    key: 'space',
    label: '우주/천문',
    imagePath: getInterestImagePath('space'),
  ),
  InterestInfo(
    key: 'animals',
    label: '동물/동물원',
    imagePath: getInterestImagePath('animals'),
  ),
  InterestInfo(
    key: 'marine',
    label: '바다/수족관',
    imagePath: getInterestImagePath('marine'),
  ),
  InterestInfo(
    key: 'art',
    label: '미술/전시',
    imagePath: getInterestImagePath('art'),
  ),
  InterestInfo(
    key: 'crafts',
    label: '만들기/공예',
    imagePath: getInterestImagePath('crafts'),
  ),
  InterestInfo(
    key: 'history',
    label: '역사/문화재',
    imagePath: getInterestImagePath('history'),
  ),
  InterestInfo(
    key: 'science',
    label: '실험/과학',
    imagePath: getInterestImagePath('science'),
  ),
  InterestInfo(
    key: 'sports',
    label: '운동/체험활동',
    imagePath: getInterestImagePath('sports'),
  ),
];

/// 관심사 키들의 맵
Map<String, String> get interestKeyMap => {
  for (InterestInfo interest in allInterests) interest.key: interest.label,
};

/// 점수별 색상을 반환하는 유틸리티 함수들

/// 관심사별 적합도 점수에 따른 색상 반환 (0.0~10.0 범위)
/// 8.0 이상: 성공/파란색, 6.0 이상: 파란색, 4.0 이상: 경고, 이하: 회색
Color getInterestScoreColor(double score, AppTheme theme) {
  if (score >= 8.0) return Colors.green;
  if (score >= 6.0) return Colors.blue;
  if (score >= 4.0) return Colors.orange;
  return theme.color.textSecondary;
}

/// 일반 평점 점수에 따른 색상 반환 (1.0~5.0 범위)
/// 4.0 이상: 성공, 3.0 이상: 파란색, 2.0 이상: 경고, 이하: 에러
Color getScoreColor(double score, AppTheme theme) {
  if (score >= 4.0) return Colors.green;
  if (score >= 3.0) return Colors.blue;
  if (score >= 2.0) return Colors.orange;
  return Colors.red;
}
