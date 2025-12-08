import 'package:intl/intl.dart';

extension LetterSlice on String {
  /// 주어진 길이만큼 문자열을 잘라서 반환합니다.
  /// 만약 문자열의 길이가 주어진 길이보다 크면, 잘린 문자열 뒤에 '...'을 추가합니다.
  String sliceToNumber({int? count = 5}) =>
      length > count! ? '${substring(0, count)}...' : this;
}

extension InputValidate on String {
  /// 이메일 포맷을 검증합니다.
  /// 유효한 이메일 형식이면 true를 반환하고, 그렇지 않으면 false를 반환합니다.
  bool isValidEmailFormat() {
    return RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
    ).hasMatch(this);
  }

  /// 대쉬를 포함하는 010 휴대폰 번호 포맷을 검증합니다.
  /// 형식이 맞으면 true를 반환하고, 그렇지 않으면 false를 반환합니다.
  bool isValidPhoneNumberFormat() {
    return RegExp(r'^010-?([0-9]{4})-?([0-9]{4})$').hasMatch(this);
  }
}

extension AddressFormat on String {
  /// 주소에서 동(洞) 이름을 제거하고 시/구까지만 표시합니다.
  /// 예: "서울시 은평구 사당동" -> "서울시 은평구"
  /// 예: "서울특별시 은평구 사당동" -> "서울특별시 은평구"
  /// 예: "경기도 성남시 분당구 삼평동" -> "경기도 성남시 분당구"
  String extractCityAndDistrict() {
    // 정규식을 사용하여 시/구까지 추출
    // 패턴: (시/도 이름)(시/구 이름)까지만 추출
    final regex = RegExp(r'^([^동]*(?:시|도))\s*([^동]*(?:구|시|군))');
    final match = regex.firstMatch(this);

    if (match != null) {
      return '${match.group(1)} ${match.group(2)}';
    }

    // 매치되지 않는 경우, 원본 문자열에서 마지막 동 이름만 제거
    final parts = split(' ');
    if (parts.length >= 3) {
      // 마지막 부분이 '동'으로 끝나면 제거
      if (parts.last.endsWith('동')) {
        return parts.sublist(0, parts.length - 1).join(' ');
      }
    }

    // 그 외의 경우 원본 반환
    return this;
  }
}

extension Convert on DateTime? {
  /// DateTime 객체를 'yyyy-MM-dd' 형식의 문자열로 변환합니다.
  String dateTimeToString() {
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    return this == null ? '' : formatter.format(this!);
  }

  /// DateTime 객체를 'yy-MM-dd' 형식의 문자열로 변환합니다.
  String dateTimeToStringWith2DigitsYear() {
    final DateFormat formatter = DateFormat('yy-MM-dd');
    return this == null ? '' : formatter.format(this!);
  }

  /// DateTime 객체를 'yyyy년 MM월 dd일' 형식의 문자열로 변환합니다.
  String dateTimeToKoreanString() {
    final DateFormat formatter = DateFormat('yyyy년 MM월 dd일');
    return this == null ? '' : formatter.format(this!);
  }

  /// DateTime 객체를 'yyyy-MM-dd HH:mm:ss' 형식의 문자열로 변환합니다.
  String dateTimeToStringSpecifically() {
    final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
    return this == null ? '' : formatter.format(this!);
  }

  /// DateTime 객체를 'yyyy-MM-dd HH:mm' 형식의 문자열로 변환합니다.
  String dateTimeToStringWithHourAndMinute() {
    final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm');
    return this == null ? '' : formatter.format(this!);
  }

  /// DateTime 객체를 'yy-MM-dd HH:mm' 형식의 문자열로 변환합니다.
  String dateTimeToString2DigitYearWithHourAndMinute() {
    final DateFormat formatter = DateFormat('yy-MM-dd HH:mm');
    return this == null ? '' : formatter.format(this!);
  }

  /// DateTime 객체를 'HH:mm' 형식의 문자열로 변환합니다.
  String dateTimeToStringOnlyHourAndMinute() {
    final DateFormat formatter = DateFormat('HH:mm');
    return this == null ? '' : formatter.format(this!);
  }
}
