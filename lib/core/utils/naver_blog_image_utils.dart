import 'naver_blog_utils.dart';

/// 이미지 URL 캐시 - 메모리 기반 캐싱 (최대 100개 항목)
final Map<String, Future<String?>> _imageUrlCache = <String, Future<String?>>{};
const int _maxCacheSize = 100;

/// 캐시를 고려한 네이버 블로그 이미지 URL 가져오기
Future<String?> fetchNaverBlogImage(String blogUrl) async {
  if (blogUrl.isEmpty) return null;

  // 캐시에서 확인
  if (_imageUrlCache.containsKey(blogUrl)) {
    return await _imageUrlCache[blogUrl];
  }

  // 캐시 크기 제한 - LRU 방식으로 가장 오래된 항목 제거
  if (_imageUrlCache.length >= _maxCacheSize) {
    final oldestKey = _imageUrlCache.keys.first;
    _imageUrlCache.remove(oldestKey);
  }

  // 캐시에 없으면 새로 요청하여 캐시에 저장 (에러 발생 시 null 반환)
  final future = NaverBlogUtils.getFirstContentImageUrl(blogUrl).catchError((e) {
    // DNS 조회 실패, 네트워크 오류 등 발생 시 null 반환 (폴백 이미지 사용)
    print('NaverBlog image extraction failed: $e');
    return null;
  });
  _imageUrlCache[blogUrl] = future;

  return await future;
}

/// 캐시 초기화 (필요 시 사용)
void clearImageUrlCache() {
  _imageUrlCache.clear();
}
