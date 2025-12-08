/// 주소 관련 유틸리티 함수들
class AddressUtils {
  AddressUtils._();

  /// 주소 문자열에서 앞 두 단어만 남겨 짧게 만든다.
  ///
  /// 예시:
  /// - "서울특별시 강남구 역삼동" -> "서울특별시 강남구"
  /// - "경기도 성남시" -> "경기도 성남시"
  ///
  /// [address] 원본 주소 문자열
  /// [maxWords] 최대 단어 수 (기본값: 2)
  ///
  /// Returns: 축약된 주소 문자열
  static String getShortAddress(String address, {int maxWords = 2}) {
    if (address.isEmpty) return address;

    final parts = address.split(' ');
    if (parts.length <= maxWords) return address;

    return parts.sublist(0, maxWords).join(' ');
  }

  /// 주소에서 시/도 이름만 추출
  ///
  /// 예시:
  /// - "서울특별시 강남구 역삼동" -> "서울특별시"
  /// - "경기도 성남시 분당구" -> "경기도"
  static String getProvince(String address) {
    return getShortAddress(address, maxWords: 1);
  }

  /// 주소에서 구/군 레벨까지 추출
  ///
  /// 예시:
  /// - "서울특별시 강남구 역삼동 123" -> "서울특별시 강남구"
  static String getCityDistrict(String address) {
    return getShortAddress(address, maxWords: 2);
  }
}
