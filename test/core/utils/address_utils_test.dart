import 'package:flutter_test/flutter_test.dart';
import 'package:museum_hunter/core/utils/address_utils.dart';

void main() {
  group('AddressUtils.getShortAddress', () {
    test('긴 주소에서 앞 두 단어만 반환', () {
      expect(AddressUtils.getShortAddress('서울특별시 강남구 역삼동 123-45'), '서울특별시 강남구');
    });

    test('정확히 두 단어인 주소는 그대로 반환', () {
      expect(AddressUtils.getShortAddress('경기도 성남시'), '경기도 성남시');
    });

    test('한 단어 주소는 그대로 반환', () {
      expect(AddressUtils.getShortAddress('서울특별시'), '서울특별시');
    });

    test('빈 문자열은 그대로 반환', () {
      expect(AddressUtils.getShortAddress(''), '');
    });

    test('maxWords 파라미터로 단어 수 조절', () {
      expect(
        AddressUtils.getShortAddress('서울특별시 강남구 역삼동 123', maxWords: 3),
        '서울특별시 강남구 역삼동',
      );
    });

    test('maxWords가 실제 단어 수보다 큰 경우 전체 반환', () {
      expect(
        AddressUtils.getShortAddress('서울특별시 강남구', maxWords: 5),
        '서울특별시 강남구',
      );
    });
  });

  group('AddressUtils.getProvince', () {
    test('시/도 이름만 추출', () {
      expect(AddressUtils.getProvince('서울특별시 강남구 역삼동'), '서울특별시');
      expect(AddressUtils.getProvince('경기도 성남시 분당구'), '경기도');
    });
  });

  group('AddressUtils.getCityDistrict', () {
    test('시/도 + 구/군 레벨까지 추출', () {
      expect(AddressUtils.getCityDistrict('서울특별시 강남구 역삼동 123'), '서울특별시 강남구');
      expect(AddressUtils.getCityDistrict('경기도 성남시 분당구 서현동'), '경기도 성남시');
    });
  });
}
