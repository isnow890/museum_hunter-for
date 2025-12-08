/// 아바타 관련 유틸리티
class AvatarUtils {
  /// 아바타 베이스 ID로부터 모든 표정 이미지 경로 리스트 생성
  /// 예: 'm1' -> ['assets/details/avatars/male/m1-1.png', 'm1-2.png', 'm1-3.png']
  static List<String> getAvatarExpressions(String avatarBaseId) {
    if (avatarBaseId.isEmpty) return [];
    
    // 성별 구분 (m = male, f = female)
    final gender = avatarBaseId.startsWith('m') ? 'male' : 'female';
    final basePath = 'assets/images/children/avatars/$gender';
    
    return [
      '$basePath/$avatarBaseId-1.png', // 기본/행복 표정
      '$basePath/$avatarBaseId-2.png', // 보통 표정
      '$basePath/$avatarBaseId-3.png', // 실망/슬픈 표정
    ];
  }
  
  /// 추천 점수에 따른 표정 선택
  /// 점수 범위: 0~100
  static String getAvatarByScore(String avatarBaseId, double score) {
    if (avatarBaseId.isEmpty) return '';
    
    final expressions = getAvatarExpressions(avatarBaseId);
    if (expressions.isEmpty) return '';
    
    // 점수에 따른 표정 선택
    if (score >= 70) {
      return expressions[0]; // 행복한 표정 (70점 이상)
    } else if (score >= 40) {
      return expressions[1]; // 보통 표정 (40~69점)
    } else {
      return expressions[2]; // 실망한 표정 (39점 이하)
    }
  }

  /// 추천 점수 기준(90/70)으로 표정 선택 - 리스트 카드 전용
  ///
  /// - 90점 이상: `-1.png`
  /// - 70점 이상: `-2.png`
  /// - 그 외: `-3.png`
  static String getAvatarByScoreStrict(String avatarBaseId, double score) {
    if (avatarBaseId.isEmpty) return '';
    final gender = avatarBaseId.startsWith('m') ? 'male' : 'female';
    final basePath = 'assets/images/children/avatars/$gender';

    final String suffix;
    if (score >= 90) {
      suffix = '-1.png';
    } else if (score >= 70) {
      suffix = '-2.png';
    } else {
      suffix = '-3.png';
    }
    return '$basePath/$avatarBaseId$suffix';
  }
  
  /// 기본 표정 이미지 경로 반환 (점수 없을 때)
  static String getDefaultAvatar(String avatarBaseId) {
    if (avatarBaseId.isEmpty) return '';
    
    final expressions = getAvatarExpressions(avatarBaseId);
    return expressions.isNotEmpty ? expressions[0] : '';
  }
  
  /// 전체 경로에서 베이스 ID 추출
  /// 예: 'assets/details/avatars/male/m1-1.png' -> 'm1'
  static String extractBaseIdFromPath(String fullPath) {
    if (fullPath.isEmpty) return '';
    
    // 파일명만 추출
    final fileName = fullPath.split('/').last;
    
    // 확장자 제거
    final nameWithoutExt = fileName.split('.').first;
    
    // '-1', '-2', '-3' 부분 제거하여 베이스 ID 추출
    final parts = nameWithoutExt.split('-');
    if (parts.length >= 2) {
      // 마지막 부분이 숫자인지 확인
      final lastPart = parts.last;
      if (int.tryParse(lastPart) != null) {
        // 숫자 부분 제거하고 베이스 ID 반환
        return parts.sublist(0, parts.length - 1).join('-');
      }
    }
    
    return nameWithoutExt;
  }
  
  /// 사용 가능한 아바타 베이스 ID 목록
  static const List<String> availableAvatarBaseIds = [
    // 남성 아바타
    'm1', 'm2', 'm3',
    // 여성 아바타 (향후 추가 시)
    // 'f1', 'f2', 'f3',
  ];
}
