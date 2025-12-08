import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/res/palette.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/buttons/common/button.dart';
import '../../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../common/widgets/async_value_widget.dart';
import '../favorite_book_icon.dart';
import '../recommended_books_section.dart';
import '../../data/models/naver_book_models.dart';
import '../../screens/book_detail_screen.dart';
import '../../../../gen/assets.gen.dart';

class BookDetailInfoTab extends ConsumerWidget {
  const BookDetailInfoTab({
    super.key,
    required this.initialBook,
    required this.detailAsync,
  });

  final NaverBookItemModel initialBook;
  final AsyncValue<NaverBookItemModel?> detailAsync;

  Future<void> _copyToClipboard(String text, BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      showToast('복사되었습니다');
    }
  }

  String _formatPrice(int? price) {
    if (price == null || price == 0) return '';
    return '${price.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]},')}원';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return AsyncValueWidget<NaverBookItemModel?>(
      value: detailAsync,
      loading: const Center(child: CircularProgressIndicator()),
      // loading: _buildContent(context, theme, ref, initialBook, isLoading: true),
      error: _buildContent(context, theme, ref, initialBook),
      dataBuilder: (book) {
        final resolved = book ?? initialBook;
        return _buildContent(context, theme, ref, resolved);
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppTheme theme,
    WidgetRef ref,
    NaverBookItemModel book,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(theme.spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 썸네일 이미지와 기본 정보
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 썸네일 이미지 + 즐겨찾기 버튼 Stack으로 감싸기
              Stack(
                children: [
                  Container(
                    width: 120,
                    height: 180,
                    decoration: BoxDecoration(
                      borderRadius: theme.shape.md,
                      border: Border.all(
                        color: theme.color.borderColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: theme.shape.md,
                      child: CustomCachedNetworkImageWidget(
                        imageUrl: book.image,
                        fit: BoxFit.cover,
                        fallbackAsset:
                            'assets/images/place_holders/book_place_holder.png',
                      ),
                    ),
                  ),
                  FavoriteBookIcon(book: book, size: 28, useBookmark: true),
                ],
              ),
              SizedBox(width: theme.spacing.large),
              // 기본 정보
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 제목
                    GestureDetector(
                      onTap: () =>
                          _copyToClipboard(book.title ?? '제목 없음', context),
                      child: Text(
                        book.title ?? '제목 없음',
                        style: theme.typo.subtitle1.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.color.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(height: theme.spacing.small),
                    // 저자
                    if (book.author != null && book.author!.isNotEmpty) ...[
                      Text(
                        _stripHtml(book.author!),
                        style: theme.typo.body1.copyWith(
                          color: theme.color.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: theme.spacing.xSmall),
                    ],
                    // 출판사 · 발간년도
                    if ((book.publisher != null &&
                            book.publisher!.isNotEmpty) ||
                        (book.pubdate != null && book.pubdate!.isNotEmpty)) ...[
                      Text(
                        [
                          if (book.publisher != null &&
                              book.publisher!.isNotEmpty)
                            book.publisher!,
                          if (book.pubdate != null && book.pubdate!.isNotEmpty)
                            (book.pubdate!.length >= 4)
                                ? book.pubdate!.substring(0, 4)
                                : book.pubdate!,
                        ].where((s) => s.isNotEmpty).join(' · '),
                        style: theme.typo.body1.copyWith(
                          color: theme.color.textSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: theme.spacing.small),
                    ],
                    // ISBN 정보 추가
                    if (book.isbn != null && book.isbn!.isNotEmpty) ...[
                      GestureDetector(
                        onTap: () => _copyToClipboard(book.isbn!, context),
                        child: Row(
                          children: [
                            Text(
                              'ISBN',
                              style: theme.typo.body2.copyWith(
                                color: theme.color.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(width: theme.spacing.small),
                            Expanded(
                              child: Text(
                                book.isbn!,
                                style: theme.typo.body2.copyWith(
                                  color: theme.color.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: theme.spacing.small),
                    ],
                    // 가격 정보 추가
                    if (book.discount != null && book.discount! > 0) ...[
                      Row(
                        children: [
                          Text(
                            '가격',
                            style: theme.typo.body2.copyWith(
                              color: theme.color.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: theme.spacing.small),
                          Expanded(
                            child: Text(
                              _formatPrice(book.discount),
                              style: theme.typo.body2.copyWith(
                                color: theme.color.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: theme.spacing.small),
                      // 네이버 책 구매 링크 버튼
                      if (book.link != null && book.link!.isNotEmpty) ...[
                        Button(
                          onPressed: () async {
                            final uri = Uri.tryParse(book.link!);
                            if (uri != null && await canLaunchUrl(uri)) {
                              await launchUrl(uri);
                            }
                          },
                          text: '네이버책',
                          pngPath: Assets.images.auth.providers.naver.path,
                          backgroundColor: Palette.naver,
                          color: theme.color.onPrimary,
                          size: ButtonSize.small,
                        ),
                        SizedBox(height: theme.spacing.small),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: theme.spacing.extraLarge),

          // 책 설명
          if (book.description != null && book.description!.isNotEmpty) ...[
            Text(
              '책 소개',
              style: theme.typo.subtitle1.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.color.textPrimary,
              ),
            ),
            SizedBox(height: theme.spacing.medium),
            Text(
              _stripHtml(book.description!),
              style: theme.typo.body1.copyWith(
                color: theme.color.textPrimary,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: theme.spacing.large),
          ],

          // 추천도서 섹션 (ISBN이 있는 경우에만)
          if (book.isbn != null && book.isbn!.isNotEmpty) ...[
            // 다독자를 위한 추천도서 (데이터 로딩이 느려서 주석처리)
            // RecommendedBooksSection(
            //   isbn13: book.isbn!,
            //   type: 'reader',
            //   onSelect: (selectedBook) {
            //     // TODO: 도서 상세 화면으로 이동
            //     // 현재는 같은 화면이므로 필요시 구현
            //   },
            // ),

            // 마니아를 위한 추천도서 (이 책과 함께 읽은 책)
            RecommendedBooksSection(
              isbn13: book.isbn!,
              type: 'mania',
              onSelect: (selectedBook) {
                // 추천도서 클릭 시 해당 도서 상세 화면으로 이동
                context.pushNamed(
                  BookDetailScreen.routeName,
                  extra: selectedBook,
                );
              },
            ),

            SizedBox(height: theme.spacing.large),
          ],
        ],
      ),
    );
  }

  String _stripHtml(String value) {
    return value.replaceAll(RegExp(r'<[^>]*>'), '');
  }
}
