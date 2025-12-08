import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../data/models/naver_book_models.dart';

/// 라이브 검색 결과 카드 (검색어 하이라이트 포함)
class BookSearchLiveResultCard extends ConsumerWidget {
  const BookSearchLiveResultCard({
    super.key,
    required this.book,
    required this.searchQuery,
    required this.onTap,
  });

  final NaverBookItemModel book;
  final String searchQuery;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(theme.spacing.medium),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: theme.color.borderColor,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 책 커버 이미지
            ClipRRect(
              borderRadius: theme.shape.sm,
              child: SizedBox(
                width: 60,
                height: 85,
                child: CustomCachedNetworkImageWidget(
                  imageUrl: book.image,
                  fit: BoxFit.cover,
                  fallbackAsset: 'assets/images/place_holders/book_place_holder.png',
                ),
              ),
            ),
            SizedBox(width: theme.spacing.medium),
            // 책 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 제목 (하이라이트)
                  _buildHighlightedText(
                    text: book.title ?? '제목 미상',
                    query: searchQuery,
                    style: theme.typo.subtitle2.copyWith(
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                    highlightStyle: theme.typo.subtitle2.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.color.primary,
                      backgroundColor: theme.color.primary.withValues(alpha: 0.15),
                      height: 1.3,
                    ),
                    maxLines: 2,
                  ),
                  SizedBox(height: theme.spacing.extraSmall),
                  // 저자 (하이라이트)
                  if ((book.author ?? '').isNotEmpty)
                    _buildHighlightedText(
                      text: book.author!,
                      query: searchQuery,
                      style: theme.typo.body2.copyWith(
                        color: theme.color.textSecondary,
                      ),
                      highlightStyle: theme.typo.body2.copyWith(
                        color: theme.color.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                    ),
                  // 출판사 & 발간년도
                  if ((book.publisher ?? '').isNotEmpty ||
                      (book.pubdate ?? '').isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: theme.spacing.extraSmall),
                      child: Row(
                        children: [
                          if ((book.publisher ?? '').isNotEmpty)
                            Flexible(
                              child: Text(
                                book.publisher!,
                                style: theme.typo.body2.copyWith(
                                  color: theme.color.textTertiary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          if ((book.publisher ?? '').isNotEmpty &&
                              (book.pubdate ?? '').isNotEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: theme.spacing.extraSmall,
                              ),
                              child: Text(
                                '·',
                                style: theme.typo.body2.copyWith(
                                  color: theme.color.textTertiary,
                                ),
                              ),
                            ),
                          if ((book.pubdate ?? '').isNotEmpty)
                            Text(
                              _formatPubDate(book.pubdate!),
                              style: theme.typo.body2.copyWith(
                                color: theme.color.textTertiary,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 검색어 하이라이트가 적용된 텍스트 위젯 생성
  Widget _buildHighlightedText({
    required String text,
    required String query,
    required TextStyle style,
    required TextStyle highlightStyle,
    int maxLines = 1,
  }) {
    // HTML 태그 제거
    final cleanText = _removeHtmlTags(text);
    final cleanQuery = query.trim();

    if (cleanQuery.isEmpty) {
      return Text(
        cleanText,
        style: style,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
      );
    }

    // 대소문자 구분 없이 검색어 찾기
    final lowerText = cleanText.toLowerCase();
    final lowerQuery = cleanQuery.toLowerCase();

    final List<TextSpan> spans = [];
    int currentIndex = 0;

    while (currentIndex < cleanText.length) {
      final matchIndex = lowerText.indexOf(lowerQuery, currentIndex);

      if (matchIndex == -1) {
        // 남은 텍스트 추가
        if (currentIndex < cleanText.length) {
          spans.add(
            TextSpan(
              text: cleanText.substring(currentIndex),
              style: style,
            ),
          );
        }
        break;
      }

      // 매치 이전 텍스트 추가
      if (matchIndex > currentIndex) {
        spans.add(
          TextSpan(
            text: cleanText.substring(currentIndex, matchIndex),
            style: style,
          ),
        );
      }

      // 하이라이트된 매치 텍스트 추가
      spans.add(
        TextSpan(
          text: cleanText.substring(matchIndex, matchIndex + cleanQuery.length),
          style: highlightStyle,
        ),
      );

      currentIndex = matchIndex + cleanQuery.length;
    }

    return RichText(
      text: TextSpan(children: spans),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// HTML 태그 제거 (네이버 API는 <b> 태그를 포함할 수 있음)
  String _removeHtmlTags(String htmlString) {
    final exp = RegExp(r'<[^>]*>', multiLine: true, caseSensitive: false);
    return htmlString.replaceAll(exp, '');
  }

  /// 발간일 포맷팅
  String _formatPubDate(String pubdate) {
    if (pubdate.length == 8) {
      return '${pubdate.substring(0, 4)}.${pubdate.substring(4, 6)}';
    }
    if (pubdate.length == 6) {
      return '${pubdate.substring(0, 4)}.${pubdate.substring(4, 6)}';
    }
    return pubdate;
  }
}
