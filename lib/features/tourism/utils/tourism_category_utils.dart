/// TourAPI contentTypeId를 한국어 카테고리명으로 변환하는 유틸리티 클래스
class TourismCategoryUtils {
  /// TourAPI 공식 contentTypeId를 한국어 카테고리명으로 변환
  ///
  /// TourAPI 공식 기준:
  /// - 12: 관광지
  /// - 14: 문화시설
  /// - 15: 축제공연행사
  /// - 25: 여행코스
  /// - 28: 레포츠
  /// - 32: 숙박
  /// - 38: 쇼핑
  /// - 39: 음식점
  static String getCategoryLabel(String contentTypeId) {
    switch (contentTypeId) {
      case '12':
        return '관광지';
      case '14':
        return '문화시설';
      case '15':
        return '축제';
      case '25':
        return '여행코스';
      case '28':
        return '레포츠';
      case '32':
        return '숙박';
      case '38':
        return '쇼핑';
      case '39':
        return '음식점';
      default:
        return '기타';
    }
  }

  /// 축제 관련 카테고리인지 확인
  static bool isFestivalCategory(String contentTypeId) {
    return contentTypeId == '15'; // 축제공연행사
  }

  /// 숙박 관련 카테고리인지 확인
  static bool isAccommodationCategory(String contentTypeId) {
    return contentTypeId == '32'; // 숙박시설
  }

  /// 음식 관련 카테고리인지 확인
  static bool isFoodCategory(String contentTypeId) {
    return contentTypeId == '39'; // 음식점
  }

  /// 관광/문화 관련 카테고리인지 확인
  static bool isCulturalCategory(String contentTypeId) {
    return ['12', '14'].contains(contentTypeId); // 관광지, 문화시설
  }

  /// 활동/레포츠 관련 카테고리인지 확인
  static bool isActivityCategory(String contentTypeId) {
    return ['25', '28'].contains(contentTypeId); // 여행코스, 레포츠
  }

  /// 모든 카테고리 목록 반환
  static List<String> getAllCategoryLabels() {
    return [
      '관광지',
      '문화시설',
      '축제',
      '여행코스',
      '레포츠',
      '숙박',
      '쇼핑',
      '음식점',
      '기타',
    ];
  }

  /// contentTypeId 목록 반환
  static List<String> getAllContentTypeIds() {
    return [
      '12', // 관광지
      '14', // 문화시설
      '15', // 축제공연행사
      '25', // 여행코스
      '28', // 레포츠
      '32', // 숙박시설
      '38', // 쇼핑
      '39', // 음식점
    ];
  }
}