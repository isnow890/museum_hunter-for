/// 자녀 관심사 카테고리와 관련된 유틸리티 함수들

/// 관심사별 이모지를 반환합니다
String getInterestEmoji(String interest) {
  switch (interest) {
    case 'dinosaur':
      return '🦕';
    case 'space':
      return '🚀';
    case 'animals':
      return '🐾';
    case 'marine':
      return '🐙';
    case 'art':
      return '🎨';
    case 'crafts':
      return '🎭';
    case 'history':
      return '🏺';
    case 'science':
      return '🔬';
    case 'sports':
      return '⚽';
    default:
      return '✨';
  }
}

/// 관심사별 표시명을 반환합니다 (한국어)
String getInterestDisplayName(String interest) {
  switch (interest) {
    case 'dinosaur':
      return '공룡';
    case 'space':
      return '우주/천문';
    case 'animals':
      return '동물/동물원';
    case 'marine':
      return '바다/수족관';
    case 'art':
      return '미술/전시';
    case 'crafts':
      return '만들기/공예';
    case 'history':
      return '역사/문화재';
    case 'science':
      return '실험/과학';
    case 'sports':
      return '운동/체험활동';
    default:
      return interest;
  }
}

/// 관심사별 상세 설명을 반환합니다
String getInterestDescription(String interest) {
  switch (interest) {
    case 'dinosaur':
      return '자연사박물관 등';
    case 'space':
      return '과학관, 천문대';
    case 'animals':
      return '동물원, 생태관';
    case 'marine':
      return '아쿠아리움, 해양관';
    case 'art':
      return '미술관, 그림 그리기';
    case 'crafts':
      return '체험관, 공예 활동';
    case 'history':
      return '박물관, 유적지';
    case 'science':
      return '과학관, 체험 과학';
    case 'sports':
      return '체험관, 놀이시설';
    default:
      return '';
  }
}

/// 모든 관심사 카테고리 목록을 반환합니다
List<String> getAllInterestCategories() {
  return [
    'dinosaur',
    'space', 
    'animals',
    'marine',
    'art',
    'crafts',
    'history',
    'science',
    'sports',
  ];
}

/// 관심사별 정보를 포함한 객체를 반환합니다
class InterestInfo {
  final String id;
  final String emoji;
  final String displayName;
  final String description;

  const InterestInfo({
    required this.id,
    required this.emoji,
    required this.displayName, 
    required this.description,
  });
}

/// 모든 관심사 정보를 반환합니다
List<InterestInfo> getAllInterestInfos() {
  final categories = getAllInterestCategories();
  return categories.map((category) => InterestInfo(
    id: category,
    emoji: getInterestEmoji(category),
    displayName: getInterestDisplayName(category),
    description: getInterestDescription(category),
  )).toList();
}