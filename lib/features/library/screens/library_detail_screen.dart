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
import '../data/models/library_book_info_model.dart';
import '../providers/data4_library_provider.dart';
import '../widgets/library_detail/library_info_tab.dart';
import '../widgets/library_detail/library_nearby_tab.dart';
import '../widgets/library_detail/popular_books_widget.dart';

class LibraryDetailScreen extends ConsumerStatefulWidget {
  const LibraryDetailScreen({super.key, required this.library});

  static const String routeName = 'library-detail';

  final LibraryBookInfoModel library;

  @override
  ConsumerState<LibraryDetailScreen> createState() =>
      _LibraryDetailScreenState();
}

class _LibraryDetailScreenState extends ConsumerState<LibraryDetailScreen> {
  static const int _blogTabIndex = 2;

  late final ScrollController _nestedScrollController;
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _nestedScrollController = ScrollController();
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
    _prefetchPopularBooks();

    return DefaultTabController(
      length: 4,
      child: DefaultLayout(
        layout: LayoutConfig(backgroundColor: theme.color.onSurface),
        child: Builder(
          builder: (context) {
            _attachTabController(DefaultTabController.of(context));
            return NestedScrollView(
              controller: _nestedScrollController,
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  CommonSliverAppBar(title: widget.library.name),
                  _buildTabBarHeader(theme),
                ];
              },
              body: _buildTabViews(),
            );
          },
        ),
      ),
    );
  }

  void _prefetchPopularBooks() {
    final ageRanges = [(0, 3), (4, 7), (8, 13), (20, null)];
    for (final (fromAge, toAge) in ageRanges) {
      ref.watch(
        data4LibraryPopularBooksNotifierProvider(
          libraryCode: widget.library.code,
          fromAge: fromAge,
          toAge: toAge,
          pageNo: 1,
          pageSize: 10,
        ),
      );
    }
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
        Tab(text: '정보'),
        Tab(text: '인기도서'),
        Tab(text: '블로그'),
        Tab(text: '주변'),
      ],
    );
  }

  Widget _buildTabViews() {
    return TabBarView(
      physics: const NeverScrollableScrollPhysics(),
      children: [
        KeepAliveWrapper(child: LibraryInfoTab(library: widget.library)),
        KeepAliveWrapper(child: PopularBooksWidget(library: widget.library)),
        KeepAliveWrapper(
          child: NaverBlogTab(
            placeName: '${widget.library.name} 도서관',
            filters: const [
              '📚 이용후기',
              '🅿️ 주차정보',
              '👶 아이와함께',
              '💺 시설안내',
              '📖 프로그램',
              '⏰ 이용팁',
            ],
          ),
        ),
        KeepAliveWrapper(child: LibraryNearbyTab(library: widget.library)),
      ],
    );
  }
}
