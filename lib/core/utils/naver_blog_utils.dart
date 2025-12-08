import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:html/parser.dart' as parser;

import '../constants/data.dart';

/// 네이버 블로그에서 이미지를 추출하는 유틸리티
class NaverBlogUtils {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(milliseconds: CONNECTION_TIME_OUT),
      receiveTimeout: const Duration(milliseconds: RECEIVE_TIME_OUT),
    ),
  );

  /// 네이버 블로그 URL을 모바일 버전 URL로 변환
  static String _convertToMobileUrl(String blogUrl) {
    // 이미 모바일 URL인 경우
    if (blogUrl.contains('m.blog.naver.com')) {
      return blogUrl;
    }

    // 일반 네이버 블로그 URL의 경우
    if (blogUrl.contains('blog.naver.com')) {
      // blog.naver.com/{userId}/{postId} 형식인 경우
      final regex = RegExp(r'blog\.naver\.com/([^/]+)/([^?&]+)');
      final match = regex.firstMatch(blogUrl);

      if (match != null && match.groupCount >= 2) {
        final userId = match.group(1);
        final postId = match.group(2);
        return 'https://m.blog.naver.com/$userId/$postId';
      }

      // 다른 형식의 URL인 경우
      return blogUrl.replaceFirst('blog.naver.com', 'm.blog.naver.com');
    }

    return blogUrl;
  }

  /// 이미지가 네이버 블로그의 공통 이미지(아이콘, 프로필 등)인지 확인
  static bool _isCommonNaverImage(String imageUrl) {
    final commonPatterns = [
      'blogprofile',
      'pstatic.net/mylog',
      'blogpfthumb',
      'profile.blog.naver.com',
      'naver_com',
      'ssl.pstatic.net/t.static',
      'ssl.pstatic.net/static',
      'dthumb-phinf',
      'acsta.net/media',
      'data:image', // base64 인코딩된 작은 이미지
      'https://storep-phinf',
      'emoticon',
      'editor4',
      'sticker',
      'personacon',
      'naive/skinCo',
      'papermint',
      'PostListIcon',
      'blogfiles/naver',
      'blogfiles.naver.net/MjAyMjA0', // 네이버 기본 이미지(펭귄) 경로
      'blogfiles.pstatic.net/MjAyMjA4', // 네이버 기본 이미지(펭귄) 경로
      'postfiles.pstatic.net/MjAyMjA4',
    ];

    for (final pattern in commonPatterns) {
      if (imageUrl.contains(pattern)) {
        return true;
      }
    }

    // 이미지 URL이 너무 짧은 경우 (아이콘일 가능성이 큼)
    if (imageUrl.length < 40) {
      return true;
    }

    return false;
  }

  /// 이미지를 고화질 버전으로 변환합니다
  static String _convertToHighQualityImage(String imageUrl) {
    try {
      if (imageUrl.contains('pstatic.net')) {
        String highQualityUrl = imageUrl;

        // type= 파라미터 처리 (네이버 썸네일 시스템)
        if (imageUrl.contains('type=')) {
          highQualityUrl = imageUrl.replaceAllMapped(
            RegExp(r'type=[^&]*'),
            (match) => 'type=w800',
          );
        } else {
          // type 파라미터가 없으면 추가
          final separator = highQualityUrl.contains('?') ? '&' : '?';
          highQualityUrl += '${separator}type=w800';
        }

        // 기존 w=숫자&h=숫자 패턴도 처리
        highQualityUrl = highQualityUrl
            .replaceAllMapped(RegExp(r'w=\d+'), (match) => 'w=1600')
            .replaceAllMapped(RegExp(r'h=\d+'), (match) => 'h=1200');

        // 품질 파라미터는 네이버 CDN에서 지원되지 않을 수 있으므로 제거

        return highQualityUrl;
      }
    } catch (e) {
      // ignore: avoid_print
      print('HQ convert failed: $e');
    }

    return imageUrl;
  }

  /// 네이버 블로그 포스트의 실제 본문 이미지를 가져옵니다.
  static Future<String?> getFirstContentImageUrl(String blogUrl) async {
    try {
      // 1. 블로그 URL을 모바일 버전으로 변환
      String mobileUrl = _convertToMobileUrl(blogUrl);
      // 2. 모바일 버전 페이지 로드 (아이폰 User-Agent 사용)
      final response = await _dio.get(
        mobileUrl,
        options: Options(
          followRedirects: true,
          validateStatus: (status) => true, // 어떤 상태 코드도 허용
          headers: {
            'User-Agent':
                'Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.0 Mobile/15E148 Safari/604.1',
          },
        ),
      );

      if (response.statusCode == 200) {
        final document = parser.parse(response.data.toString());
        // parsed

        // 3. 네이버 블로그 본문 컨테이너 찾기 - 여러 형식 시도

        // 3.1 새로운 스타일 블로그 (SE 에디터) - 이미지 모듈 찾기
        final seModules = document.getElementsByClassName('se-module-image');

        if (seModules.isNotEmpty) {
          for (var module in seModules) {
            final imgElements = module.getElementsByTagName('img');

            for (var img in imgElements) {
              // data-src 속성 우선 확인 (lazy loading)
              final dataSrc = img.attributes['data-src'];
              final src = dataSrc?.isNotEmpty == true ? dataSrc : img.attributes['src'];

              if (src != null &&
                  src.isNotEmpty &&
                  !_isCommonNaverImage(src) &&
                  src.startsWith('http')) {
                return _convertToHighQualityImage(src);
              }
            }
          }
        }

        // 3.2 본문 컨테이너에서 이미지 찾기 (메인 콘텐츠)
        final mainContent = document.getElementsByClassName(
          'se-main-container',
        );
        if (mainContent.isNotEmpty) {
          final imgElements = mainContent.first.getElementsByTagName('img');
          for (var img in imgElements) {
            // data-src 속성 우선 확인 (lazy loading)
            final dataSrc = img.attributes['data-src'];
            final src = dataSrc?.isNotEmpty == true ? dataSrc : img.attributes['src'];

            if (src != null &&
                src.isNotEmpty &&
                !_isCommonNaverImage(src) &&
                src.startsWith('http')) {
              return _convertToHighQualityImage(src);
            }
          }
        }

        // 3.3 포스트 뷰에서 이미지 찾기 (구 에디터)
        final postView = document.getElementsByClassName('post-view');
        if (postView.isNotEmpty) {
          final imgElements = postView.first.getElementsByTagName('img');
          for (var img in imgElements) {
            // data-src 속성 우선 확인 (lazy loading)
            final dataSrc = img.attributes['data-src'];
            final src = dataSrc?.isNotEmpty == true ? dataSrc : img.attributes['src'];

            if (src != null &&
                src.isNotEmpty &&
                !_isCommonNaverImage(src) &&
                src.startsWith('http')) {
              return _convertToHighQualityImage(src);
            }
          }
        }

        // 3.4 일반 이미지 태그에서 찾기 (특정 클래스 필터링)
        final allImages = document.getElementsByTagName('img');
        for (var img in allImages) {
          // data-src 속성 우선 확인 (lazy loading)
          final dataSrc = img.attributes['data-src'];
          final src = (dataSrc?.isNotEmpty == true ? dataSrc : img.attributes['src']) ?? '';
          final className = img.attributes['class'] ?? '';
          final alt = img.attributes['alt'] ?? '';

          // 실제 포스트 이미지일 가능성이 높은 이미지 찾기
          if (src.isNotEmpty &&
              src.startsWith('http') &&
              !_isCommonNaverImage(src) &&
              !className.contains('emoticon') &&
              !className.contains('profile') &&
              !alt.contains('프로필') &&
              !alt.contains('이모티콘')) {
            return _convertToHighQualityImage(src);
          }
        }
        return null;
      } else {
        return null;
      }
    } catch (e, stackTrace) {
      debugPrint('NaverBlog image extraction failed: $e');
      debugPrint('Stack: $stackTrace');
      return null;
    }
  }
}
