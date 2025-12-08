import 'package:collection/collection.dart';

/// 한국관광공사 API의 `mobileOS` 파라미터 값.
enum TourismMobileOs {
  and('AND'),
  ios('IOS'),
  web('WEB'),
  etc('ETC');

  const TourismMobileOs(this.value);

  final String value;

  static TourismMobileOs? fromString(String? raw) =>
      values.firstWhereOrNull((item) => item.value == raw?.toUpperCase());
}

/// 관광 콘텐츠 타입 식별자.
enum TourismContentType {
  attraction(12),
  culture(14),
  festival(15),
  course(25),
  leisure(28),
  accommodation(32),
  shopping(38),
  restaurant(39);

  const TourismContentType(this.id);

  final int id;

  String get idString => id.toString();

  static TourismContentType? fromId(int? id) =>
      values.firstWhereOrNull((type) => type.id == id);

  static TourismContentType? fromString(String? raw) {
    if (raw == null) {
      return null;
    }
    final parsed = int.tryParse(raw);
    return fromId(parsed);
  }
}

/// 정렬 방식 파라미터 (`arrange`).
enum TourismArrange {
  titleAsc('A'),
  modifiedAsc('C'),
  createdAsc('D'),
  distanceAsc('E'),
  titleDesc('O'),
  modifiedDesc('Q'),
  createdDesc('R'),
  distanceDesc('S');

  const TourismArrange(this.code);

  final String code;

  static TourismArrange? fromString(String? raw) =>
      values.firstWhereOrNull((item) => item.code == raw?.toUpperCase());
}

/// 관광 API 대분류(cat1) 기반 메인 카테고리.
enum TourMainCategory {
  attraction(
    cat1: 'A01',
    label: '관광지',
    emoji: '🗺️',
    accentColorValue: 0xFF2F80ED,
    relatedContentTypes: {TourismContentType.attraction},
  ),
  culture(
    cat1: 'A02',
    label: '문화·예술',
    emoji: '🎭',
    accentColorValue: 0xFF9B51E0,
    relatedContentTypes: {TourismContentType.culture},
  ),
  leisure(
    cat1: 'A03',
    label: '레저·스포츠',
    emoji: '🏄',
    accentColorValue: 0xFF27AE60,
    relatedContentTypes: {TourismContentType.leisure},
  ),
  shopping(
    cat1: 'A04',
    label: '쇼핑',
    emoji: '🛍️',
    accentColorValue: 0xFFF2994A,
    relatedContentTypes: {TourismContentType.shopping},
  ),
  restaurant(
    cat1: 'A05',
    label: '맛집',
    emoji: '🍽️',
    accentColorValue: 0xFFEB5757,
    relatedContentTypes: {TourismContentType.restaurant},
  ),
  festival(
    cat1: 'A06',
    label: '축제·행사',
    emoji: '🎉',
    accentColorValue: 0xFFBB6BD9,
    relatedContentTypes: {TourismContentType.festival},
  ),
  accommodation(
    cat1: 'B02',
    label: '숙박',
    emoji: '🛏️',
    accentColorValue: 0xFF56CCF2,
    relatedContentTypes: {TourismContentType.accommodation},
  ),
  course(
    cat1: 'C01',
    label: '추천 코스',
    emoji: '🧭',
    accentColorValue: 0xFF2D9CDB,
    relatedContentTypes: {TourismContentType.course},
  );

  const TourMainCategory({
    required this.cat1,
    required this.label,
    required this.emoji,
    required this.accentColorValue,
    required this.relatedContentTypes,
  });

  final String cat1;
  final String label;
  final String emoji;
  final int accentColorValue;
  final Set<TourismContentType> relatedContentTypes;

  static TourMainCategory? fromCat1(String? raw) {
    if (raw == null) return null;
    return values.firstWhereOrNull(
      (category) => category.cat1 == raw.toUpperCase(),
    );
  }

  static TourMainCategory? fromContentType(String? raw) {
    final contentType = TourismContentType.fromString(raw);
    if (contentType == null) return null;
    return values.firstWhereOrNull(
      (category) => category.relatedContentTypes.contains(contentType),
    );
  }

  static TourMainCategory? fromContentTypeEnum(TourismContentType? type) {
    if (type == null) return null;
    return values.firstWhereOrNull(
      (category) => category.relatedContentTypes.contains(type),
    );
  }
}

/// 관광 API 중/소분류(cat2, cat3) 정보.
class TourSubCategory {
  const TourSubCategory({
    required this.code,
    required this.label,
    this.emoji,
  });

  final String code;
  final String label;
  final String? emoji;

  @override
  String toString() => '$label($code)';

  static List<TourSubCategory> listFromCatCodes({
    String? cat1,
    String? cat2,
    String? cat3,
  }) {
    final results = <TourSubCategory>[];

    void addIfExists(String? code) {
      if (code == null || code.isEmpty) {
        return;
      }
      final normalized = code.toUpperCase();
      final mapped = _tourSubCategoryLookup[normalized];
      if (mapped != null) {
        results.add(mapped);
      }
    }

    if (cat3?.isNotEmpty == true) {
      addIfExists(cat3);
    }
    if (cat2?.isNotEmpty == true) {
      addIfExists(cat2);
    }

    if (results.isEmpty) {
      final main = TourMainCategory.fromCat1(cat1);
      if (main != null) {
        results.add(
          TourSubCategory(
            code: main.cat1,
            label: main.label,
            emoji: main.emoji,
          ),
        );
      } else {
        final fallbackCode = (cat3 ?? cat2 ?? cat1)?.toUpperCase() ?? 'UNKNOWN';
        results.add(
          TourSubCategory(
            code: fallbackCode,
            label: '기타',
          ),
        );
      }
    }

    return results;
  }
}

const Map<String, TourSubCategory> _tourSubCategoryLookup = {
  'A0101': TourSubCategory(code: 'A0101', label: '자연 관광지', emoji: '🌿'),
  'A0102': TourSubCategory(code: 'A0102', label: '관광자원', emoji: '🏞️'),
  'A0201': TourSubCategory(code: 'A0201', label: '역사관광지', emoji: '🏰'),
  'A0202': TourSubCategory(code: 'A0202', label: '휴양관광지', emoji: '⛱️'),
  'A0203': TourSubCategory(code: 'A0203', label: '체험관광지', emoji: '🧪'),
  'A0204': TourSubCategory(code: 'A0204', label: '산업관광지', emoji: '🏭'),
  'A0205': TourSubCategory(code: 'A0205', label: '건축/조형물', emoji: '🏛️'),
  'A0206': TourSubCategory(code: 'A0206', label: '문화시설', emoji: '🏟️'),
  'A0301': TourSubCategory(code: 'A0301', label: '레포츠', emoji: '🚴'),
  'A0302': TourSubCategory(code: 'A0302', label: '육상 레저', emoji: '⛰️'),
  'A0303': TourSubCategory(code: 'A0303', label: '수상 레저', emoji: '🚤'),
  'A0304': TourSubCategory(code: 'A0304', label: '항공 레저', emoji: '🪂'),
  'A0401': TourSubCategory(code: 'A0401', label: '쇼핑', emoji: '🛍️'),
  'A0502': TourSubCategory(code: 'A0502', label: '맛집', emoji: '🍛'),
  'A0601': TourSubCategory(code: 'A0601', label: '축제', emoji: '🎪'),
  'A0602': TourSubCategory(code: 'A0602', label: '공연/행사', emoji: '🎤'),
  'B0201': TourSubCategory(code: 'B0201', label: '숙박', emoji: '🏨'),
  'C0112': TourSubCategory(code: 'C0112', label: '걷기 코스', emoji: '🚶'),
  'C0113': TourSubCategory(code: 'C0113', label: '자전거 코스', emoji: '🚴'),
  'C0114': TourSubCategory(code: 'C0114', label: '힐링 코스', emoji: '🧘'),
};
