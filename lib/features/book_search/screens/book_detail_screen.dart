import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/layouts/common_sliver_app_bar.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/delegates/common_sliver_app_bar_delegate.dart';
import '../../../core/ui/widgets/keep_alive_wrapper.dart';
import '../../details/screens/helpers/details_constants.dart';
import '../../details/screens/widgets/naver_blog_tab.dart';
import '../data/models/naver_book_models.dart';
import '../providers/book_search_providers.dart';
import '../widgets/tabs/book_detail_info_tab.dart';
import '../widgets/tabs/book_library_tab.dart';
import '../widgets/tabs/book_used_book_tab.dart';

class BookDetailScreen extends ConsumerStatefulWidget {
  const BookDetailScreen({super.key, required this.initialBook});

  static const String routeName = 'book-detail';

  final NaverBookItemModel initialBook;

  @override
  ConsumerState<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends ConsumerState<BookDetailScreen> {
  static const int _blogTabIndex = 2;

  late final ScrollController _nestedScrollController;
  TabController? _tabController;

  String? get _isbn => widget.initialBook.isbn?.trim().isNotEmpty == true
      ? widget.initialBook.isbn
      : null;

  String get _blogSearchQuery {
    final title = _stripHtml(widget.initialBook.title ?? '');
    final author = _stripHtml(widget.initialBook.author ?? '');
    return '$title $author 리뷰';
  }

  @override
  void initState() {
    super.initState();
    _nestedScrollController = ScrollController();
    Future.microtask(() {
      ref.read(recentBooksProvider.notifier).add(widget.initialBook);
    });
  }

  @override
  void dispose() {
    _tabController?.removeListener(_handleTabChange);
    _nestedScrollController.dispose();
    super.dispose();
  }

  void _attachTabController(TabController? controller) {
    if (controller == null || _tabController == controller) {
      return;
    }
    _tabController?.removeListener(_handleTabChange);
    _tabController = controller;
    _tabController?.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    final controller = _tabController;
    if (controller == null || controller.indexIsChanging) {
      return;
    }
    if (controller.index == _blogTabIndex) {
      _ensureSliverAppBarVisible();
    }
  }

  void _ensureSliverAppBarVisible() {
    if (!_nestedScrollController.hasClients) {
      return;
    }
    if (_nestedScrollController.offset <= 0) {
      return;
    }
    _nestedScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final detailAsync = ref.watch(
      bookDetailInfoProvider(isbn: _isbn, title: widget.initialBook.title),
    );

    return DefaultTabController(
      length: 4,
      child: DefaultLayout(
        layout: LayoutConfig(backgroundColor: theme.color.onSurface),
        child: Builder(
          builder: (context) {
            _attachTabController(DefaultTabController.of(context));
            return NestedScrollView(
              controller: _nestedScrollController,
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                const CommonSliverAppBar(title: '도서 정보'),
                _buildTabBarHeader(theme),
              ],
              body: _buildTabBarView(detailAsync),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabBarHeader(AppTheme theme) {
    return SliverPersistentHeader(
      delegate: CommonSliverAppBarDelegate(
        _buildTabBar(theme),
        theme.color.onSurface,
      ),
      pinned: true,
      floating: false,
    );
  }

  Widget _buildTabBar(AppTheme theme) {
    return TabBar(
      isScrollable: false,
      tabAlignment: TabAlignment.fill,
      labelColor: theme.color.textPrimary,
      unselectedLabelColor: theme.color.disabledText,
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(
          width: DetailsConstants.tabIndicatorWidth,
          color: theme.color.textPrimary,
        ),
      ),
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      labelStyle: theme.typo.subtitle2.copyWith(
        fontWeight: FontWeight.bold,
        fontSize: (theme.typo.subtitle2.fontSize ?? 14) + 2,
      ),
      unselectedLabelStyle: theme.typo.subtitle2.copyWith(
        fontSize: (theme.typo.subtitle2.fontSize ?? 14) + 2,
      ),
      tabs: const [
        Tab(text: '상세 정보'),
        Tab(text: '도서관'),
        Tab(text: '블로그'),
        Tab(text: '중고 구매'),
      ],
    );
  }

  Widget _buildTabBarView(AsyncValue<NaverBookItemModel?> detailAsync) {
    return TabBarView(
      physics: const NeverScrollableScrollPhysics(),
      children: [
        KeepAliveWrapper(
          child: BookDetailInfoTab(
            initialBook: widget.initialBook,
            detailAsync: detailAsync,
          ),
        ),
        KeepAliveWrapper(
          child: BookLibraryTab(
            isbn: _isbn ?? '',
            initialBook: widget.initialBook,
          ),
        ),
        KeepAliveWrapper(
          child: NaverBlogTab(
            placeName: _blogSearchQuery,
            filters: const [
              '📝 기록 노트',
              '⭐ 독서평',
              '💬 사용 후기',
              '✨ 문장 수집',
              '📚 독서 모임',
              '📖 북 아카이브',
            ],
          ),
        ),
        KeepAliveWrapper(child: BookUsedBookTab(book: widget.initialBook)),
      ],
    );
  }

  String _stripHtml(String value) {
    return value.replaceAll(RegExp(r'<[^>]*>'), '');
  }
}
