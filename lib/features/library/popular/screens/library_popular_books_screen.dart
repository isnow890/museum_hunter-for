import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/layouts/default_layout.dart';
import '../../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../../core/ui/states/empty_state_widget.dart';
import '../../providers/data4_library_provider.dart';
import '../../data/models/data4_library_models.dart';
import '../../../book_search/data/models/naver_book_models.dart';
import '../../../book_search/screens/book_detail_screen.dart';
import '../../data/models/library_book_info_model.dart';

/// 도서관 인기도서 전체 목록 화면 (3개 탭: 영유아/유아/초등)
class LibraryPopularBooksScreen extends ConsumerStatefulWidget {
  final LibraryBookInfoModel library;

  const LibraryPopularBooksScreen({super.key, required this.library});

  static const String routeName = 'library-popular-books';

  @override
  ConsumerState<LibraryPopularBooksScreen> createState() =>
      _LibraryPopularBooksScreenState();
}

class _LibraryPopularBooksScreenState
    extends ConsumerState<LibraryPopularBooksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  bool _isProgrammaticScroll = false;

  // 각 섹션의 키와 위치 정보 (4개)
  final Map<String, GlobalKey> _sectionKeys = {
    '영유아': GlobalKey(),
    '유아': GlobalKey(),
    '초등': GlobalKey(),
    '성인': GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this); // 3 → 4
    _scrollController = ScrollController();

    // 스크롤 리스너 추가
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isProgrammaticScroll) return; // 사용자 스크롤만 반영
    // 스크롤 위치에 따라 탭 인덱스 변경
    final sections = ['영유아', '유아', '초등', '성인'];

    for (int i = 0; i < sections.length; i++) {
      final key = _sectionKeys[sections[i]];
      final context = key?.currentContext;
      if (context != null && context.mounted) {
        final RenderBox? box = context.findRenderObject() as RenderBox?;
        if (box != null) {
          final position = box.localToGlobal(Offset.zero);
          final screenHeight = MediaQuery.of(context).size.height;

          // 섹션 헤더가 상단 근처에 오면 해당 탭으로 변경
          // 상단 안내/패딩 등을 고려해 버퍼를 둠
          const topBuffer = 80.0;
          if (position.dy <= topBuffer && position.dy > -screenHeight) {
            if (_tabController.index != i) {
              _tabController.animateTo(i);
            }
            break;
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return DefaultLayout.withTitle(
      title: '${widget.library.name} 인기도서',
      canBack: true,
      layout: LayoutConfig(
        backgroundColor: theme.color.onSurface,
        resizeToAvoidBottomInset: false,
      ),
      child: Column(
        children: [
          // 탭바 (3개만)
          Container(
            color: theme.color.onSurface,
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              labelColor: theme.color.textPrimary,
              unselectedLabelColor: theme.color.disabledText,
              overlayColor: WidgetStateProperty.all(Colors.transparent),
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(
                  width: 2.0,
                  color: theme.color.textPrimary,
                ),
              ),
              indicatorPadding: const EdgeInsets.only(top: 12.0),
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle: theme.typo.subtitle2.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: (theme.typo.subtitle2.fontSize ?? 14) + 2,
              ),
              unselectedLabelStyle: theme.typo.subtitle2.copyWith(
                fontSize: (theme.typo.subtitle2.fontSize ?? 14) + 2,
              ),
              padding: EdgeInsets.zero,
              tabAlignment: TabAlignment.fill,
              labelPadding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 8.0,
              ),
              onTap: (index) {
                // 탭을 누르면 해당 섹션으로 스크롤
                final sections = ['영유아', '유아', '초등', '성인'];
                final key = _sectionKeys[sections[index]];
                final context = key?.currentContext;
                if (context != null && context.mounted) {
                  setState(() => _isProgrammaticScroll = true);
                  Scrollable.ensureVisible(
                    context,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                    alignment: 0.0, // 섹션을 상단에 맞춤
                  ).whenComplete(() {
                    // 애니메이션 직후 스크롤 리스너 재개
                    if (!mounted) return;
                    Future.delayed(const Duration(milliseconds: 50), () {
                      if (mounted) {
                        setState(() => _isProgrammaticScroll = false);
                      }
                    });
                  });
                }
              },
              tabs: const [
                Tab(text: '영유아'),
                Tab(text: '유아'),
                Tab(text: '초등'),
                Tab(text: '성인'),
              ],
            ),
          ),
          // 콘텐츠 영역
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  _buildSectionWithHeader('영유아', fromAge: 0, toAge: 3),
                  _buildSectionWithHeader('유아', fromAge: 4, toAge: 7),
                  _buildSectionWithHeader('초등', fromAge: 8, toAge: 13),
                  _buildSectionWithHeader('성인', fromAge: 20, toAge: null),
                  SizedBox(height: theme.spacing.large),
                  // 데이터 출처 안내 (하단 배치)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(theme.spacing.medium),
                    decoration: BoxDecoration(
                      color: theme.color.hintBackground,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: theme.color.primary,
                        ),
                        SizedBox(width: theme.spacing.small),
                        Expanded(
                          child: Text(
                            '도서관정보나루(data4library) 인기도서 정보 입니다',
                            style: theme.typo.body2.copyWith(
                              color: theme.color.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: theme.spacing.large),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 섹션 헤더와 콘텐츠를 함께 빌드
  Widget _buildSectionWithHeader(
    String title, {
    required int fromAge,
    required int? toAge,
  }) {
    final theme = ref.watch(themeServiceProvider);
    final asyncBooks = ref.watch(
      data4LibraryPopularBooksNotifierProvider(
        libraryCode: widget.library.code,
        fromAge: fromAge,
        toAge: toAge,
        pageNo: 1,
        pageSize: 20,
      ),
    );

    return Container(
      key: _sectionKeys[title],
      margin: EdgeInsets.only(top: theme.spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 섹션 헤더
          Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
            child: Text(
              title,
              style: theme.typo.subtitle1.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.color.textPrimary,
              ),
            ),
          ),
          SizedBox(height: theme.spacing.medium),
          // 콘텐츠
          asyncBooks.when(
            loading: () => Padding(
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.large,
                vertical: theme.spacing.large,
              ),
              child: _buildBookGridSkeleton(theme),
            ),
            error: (error, stack) => Padding(
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.large,
                vertical: theme.spacing.medium,
              ),
              child: EmptyStateWidget(
                message: '인기도서를 불러올 수 없습니다',
                actionText: '다시 시도',
                onAction: () => ref.refresh(
                  data4LibraryPopularBooksNotifierProvider(
                    libraryCode: widget.library.code,
                    fromAge: fromAge,
                    toAge: toAge,
                    pageNo: 1,
                    pageSize: 20,
                  ),
                ),
                imageSize: 80,
              ),
            ),
            data: (response) {
              if (response == null || response.books.isEmpty) {
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: theme.spacing.large,
                    vertical: theme.spacing.medium,
                  ),
                  child: const EmptyStateWidget(
                    message: '이 연령대의 인기 도서 정보가 없습니다',
                    imageSize: 80,
                  ),
                );
              }
              return _buildBookGrid(response.books);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBookGrid(List<Data4LibraryPopularBook> books) {
    final theme = ref.watch(themeServiceProvider);

    return GridView.builder(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(theme.spacing.medium),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.55, // 책 표지 비율 (폭/높이)
        crossAxisSpacing: theme.spacing.medium,
        mainAxisSpacing: theme.spacing.medium,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return _buildBookCard(book);
      },
    );
  }

  Widget _buildBookCard(Data4LibraryPopularBook book) {
    final theme = ref.watch(themeServiceProvider);

    return InkWell(
      onTap: () {
        // Data4LibraryPopularBook을 NaverBookItemModel로 변환
        final naverBook = NaverBookItemModel(
          title: book.bookName ?? '',
          image: book.bookImageUrl,
          author: book.authors ?? '',
          publisher: book.publisher ?? '',
          isbn: book.isbn13 ?? '',
          pubdate: book.publicationYear ?? '',
          description: null,
          link: book.bookDetailUrl,
          discount: null,
        );

        // 책 상세 화면으로 이동
        context.pushNamed(BookDetailScreen.routeName, extra: naverBook);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 책 표지
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: theme.shape.md,
                color: theme.color.surface,
                border: Border.all(
                  color: theme.color.borderColor.withValues(alpha: 0.2),
                ),
              ),
              child: ClipRRect(
                borderRadius: theme.shape.md,
                child: CustomCachedNetworkImageWidget(
                  imageUrl: book.bookImageUrl,
                  fit: BoxFit.cover,
                  borderRadius: theme.shape.md,
                  backgroundColor: theme.color.surface,
                  fallbackAsset:
                      'assets/images/place_holders/book_place_holder.png',
                  memCacheWidth: 400,
                  maxHeightDiskCache: 800,
                ),
              ),
            ),
          ),
          SizedBox(height: theme.spacing.small),
          // 책 제목
          Text(
            book.bookName ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.typo.body2.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.color.textPrimary,
              height: 1.2,
            ),
          ),
          SizedBox(height: theme.spacing.xSmall),
          // 저자
          Text(
            book.authors ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildBookGridSkeleton(AppTheme theme) {
    return AppSkeletonizer(
      child: GridView.builder(
        shrinkWrap: true,
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(theme.spacing.medium),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.55,
          crossAxisSpacing: theme.spacing.medium,
          mainAxisSpacing: theme.spacing.medium,
        ),
        itemCount: 6, // 6개 책 스켈레톤
        itemBuilder: (context, index) => _buildBookCardSkeleton(theme),
      ),
    );
  }

  Widget _buildBookCardSkeleton(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 책 표지 스켈레톤
        Expanded(
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: theme.shape.md,
            ),
            child: Center(
              child: Icon(
                Icons.book,
                size: 40,
                color: theme.color.hintBackground,
              ),
            ),
          ),
        ),
        SizedBox(height: theme.spacing.small),
        // 책 제목 스켈레톤
        Text(
          '도서 제목이 표시됩니다',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.typo.body2.copyWith(
            color: theme.color.hintBackground,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: theme.spacing.xSmall),
        // 저자 스켈레톤
        Text(
          '저자명',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.typo.body2.copyWith(
            color: theme.color.hintBackground,
          ),
        ),
      ],
    );
  }
}
