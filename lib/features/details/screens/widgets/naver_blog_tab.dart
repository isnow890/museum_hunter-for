import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/services/naver/naver_api_providers.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../../features/common/widgets/naver_blog_image_viewer.dart';

class NaverBlogTab extends ConsumerStatefulWidget {
  const NaverBlogTab({required this.placeName, this.filters, super.key});
  final String placeName;
  final List<String>? filters;

  @override
  ConsumerState<NaverBlogTab> createState() => _NaverBlogTabState();
}

class _NaverBlogTabState extends ConsumerState<NaverBlogTab>
    with AutomaticKeepAliveClientMixin {
  String? _selectedKeyword;
  late final ScrollController _scrollController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.positions.length != 1) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final searchKeyword = _searchKeyword;
      final naverBlog = ref.read(naverBlogApiProvider(query: searchKeyword));

      naverBlog.whenData((blogState) {
        if (blogState.hasMore && !blogState.isLoading) {
          ref
              .read(naverBlogApiProvider(query: searchKeyword).notifier)
              .loadNextPage();
        }
      });
    }
  }

  String get _searchKeyword {
    if (_selectedKeyword == null) {
      return widget.placeName;
    }
    final keyword = _selectedKeyword!
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]+', unicode: true), '')
        .trim();
    return '${widget.placeName} $keyword';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // AutomaticKeepAliveClientMixin을 위한 호출
    final theme = ref.watch(themeServiceProvider);
    final searchKeyword = _searchKeyword;
    final naverBlog = ref.watch(naverBlogApiProvider(query: searchKeyword));
    final pillPadding = _pillPadding(theme);
    final filters = widget.filters;
    final hasFilters = filters != null && filters.isNotEmpty;
    final headerExtent = hasFilters
        ? _calculatePillHeaderHeight(context, theme, filters, pillPadding)
        : 0.0;

    return naverBlog.when(
      data: (blogState) => _buildContent(
        theme: theme,
        blogState: blogState,
        filters: filters,
        hasFilters: hasFilters,
        headerExtent: headerExtent,
        pillPadding: pillPadding,
      ),
      loading: () => _buildLoadingView(
        theme: theme,
        filters: filters,
        hasFilters: hasFilters,
        headerExtent: headerExtent,
        pillPadding: pillPadding,
        previousValue: naverBlog.valueOrNull,
      ),
      error: (error, stackTrace) => _buildErrorView(theme: theme, error: error),
    );
  }

  Widget _buildLoadingView({
    required AppTheme theme,
    required List<String>? filters,
    required bool hasFilters,
    required double headerExtent,
    required EdgeInsets pillPadding,
    required BlogListState? previousValue,
  }) {
    if (previousValue != null && previousValue.items.isNotEmpty) {
      return _buildContent(
        theme: theme,
        blogState: previousValue,
        filters: filters,
        hasFilters: hasFilters,
        headerExtent: headerExtent,
        pillPadding: pillPadding,
      );
    }

    return _buildSkeletonView(
      theme: theme,
      filters: filters,
      hasFilters: hasFilters,
      headerExtent: headerExtent,
      pillPadding: pillPadding,
    );
  }

  Widget _buildSkeletonView({
    required AppTheme theme,
    required List<String>? filters,
    required bool hasFilters,
    required double headerExtent,
    required EdgeInsets pillPadding,
  }) {
    final showFilters = _shouldShowFilters(hasFilters, headerExtent);
    return Container(
      color: theme.color.surface,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          if (showFilters)
            _buildPillHeader(
              theme: theme,
              filters: filters!,
              pillPadding: pillPadding,
              headerExtent: headerExtent,
            ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              return AppSkeletonizer(
                child: Padding(
                  padding: EdgeInsets.only(bottom: theme.spacing.large),
                  child: _BlogItemSkeleton(theme: theme),
                ),
              );
            }, childCount: 3),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView({required AppTheme theme, required Object error}) {
    return Container(
      color: theme.color.surface,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red),
            SizedBox(height: theme.spacing.medium),
            Text(
              '오류가 발생했습니다',
              style: theme.typo.subtitle1.copyWith(
                color: theme.color.textPrimary,
              ),
            ),
            SizedBox(height: theme.spacing.small),
            Text(
              error.toString(),
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent({
    required AppTheme theme,
    required BlogListState blogState,
    required List<String>? filters,
    required bool hasFilters,
    required double headerExtent,
    required EdgeInsets pillPadding,
  }) {
    final showFilters = _shouldShowFilters(hasFilters, headerExtent);
    return Container(
      color: theme.color.surface,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          if (showFilters)
            _buildPillHeader(
              theme: theme,
              filters: filters!,
              pillPadding: pillPadding,
              headerExtent: headerExtent,
            ),
          _buildBlogList(theme: theme, blogState: blogState),
        ],
      ),
    );
  }

  EdgeInsets _pillPadding(AppTheme theme) {
    return EdgeInsets.symmetric(
      horizontal: theme.spacing.small,
      vertical: theme.spacing.xSmall + 2.5,
    );
  }

  double _calculatePillHeaderHeight(
    BuildContext context,
    AppTheme theme,
    List<String> filters,
    EdgeInsets pillPadding,
  ) {
    if (filters.isEmpty) {
      return 0;
    }

    final mediaQuery = MediaQuery.of(context);
    final horizontalSafePadding =
        mediaQuery.padding.left + mediaQuery.padding.right;
    final spacing = theme.spacing.small;
    final runSpacing = spacing;
    const double itemVerticalPadding = 5; // Wrap Padding(vertical: 2.5) 반영 높이
    final availableWidth =
        mediaQuery.size.width -
        horizontalSafePadding -
        (theme.spacing.medium * 2) -
        spacing;

    final textStyle = theme.typo.body2.copyWith(fontWeight: FontWeight.bold);
    final direction = Directionality.of(context);

    if (availableWidth <= 0) {
      final fallbackHeight =
          (textStyle.fontSize ?? 14) * (textStyle.height ?? 1.0) +
          pillPadding.vertical +
          itemVerticalPadding;
      return (theme.spacing.small * 2) + fallbackHeight;
    }

    double currentLineWidth = 0;
    int lineCount = 1;
    double maxPillHeight = 0;

    for (final keyword in filters) {
      final painter = TextPainter(
        text: TextSpan(text: keyword, style: textStyle),
        textDirection: direction,
        textScaler: mediaQuery.textScaler,
        maxLines: 1,
      )..layout(minWidth: 0, maxWidth: availableWidth);

      final pillWidth = painter.width + pillPadding.horizontal;
      final pillHeight =
          painter.height + pillPadding.vertical + itemVerticalPadding;

      if (pillHeight > maxPillHeight) {
        maxPillHeight = pillHeight;
      }

      final widthWithSpacing = currentLineWidth == 0
          ? pillWidth
          : pillWidth + spacing;

      if (currentLineWidth + widthWithSpacing > availableWidth) {
        lineCount += 1;
        currentLineWidth = pillWidth;
      } else {
        currentLineWidth += widthWithSpacing;
      }
    }

    if (maxPillHeight == 0) {
      maxPillHeight =
          (textStyle.fontSize ?? 14) * (textStyle.height ?? 1.0) +
          pillPadding.vertical +
          itemVerticalPadding;
    }

    final totalHeight =
        (theme.spacing.small * 2) +
        (lineCount * maxPillHeight) +
        ((lineCount - 1) * runSpacing);

    return totalHeight;
  }

  SliverPersistentHeader _buildPillHeader({
    required AppTheme theme,
    required List<String> filters,
    required EdgeInsets pillPadding,
    required double headerExtent,
  }) {
    return SliverPersistentHeader(
      pinned: false,
      floating: true,
      delegate: _PillFilterDelegate(
        theme: theme,
        filters: filters,
        selectedKeyword: _selectedKeyword,
        pillPadding: pillPadding,
        headerExtent: headerExtent,
        onKeywordSelected: _handleKeywordSelected,
      ),
    );
  }

  SliverList _buildBlogList({
    required AppTheme theme,
    required BlogListState blogState,
  }) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        if (index >= blogState.items.length) {
          if (blogState.isLoading && blogState.hasMore) {
            return Padding(
              padding: EdgeInsets.all(theme.spacing.large),
              child: const Center(
                child: AppLoadingIndicator(type: AppLoadingType.circular),
              ),
            );
          }
          return SizedBox(height: theme.spacing.extraLarge);
        }

        final blog = blogState.items[index];
        return Column(
          children: [
            _NaverBlogItemWidget(
              theme: theme,
              bloggerName: blog.bloggername,
              title: blog.title,
              date: blog.postdate,
              content: blog.description,
              blogUrl: blog.link,
            ),
            SizedBox(height: theme.spacing.small),
          ],
        );
      }, childCount: blogState.items.length + 1),
    );
  }

  void _handleKeywordSelected(String keyword) {
    setState(() {
      _selectedKeyword = keyword;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  bool _shouldShowFilters(bool hasFilters, double headerExtent) {
    return hasFilters && headerExtent > 0;
  }
}

class _NaverBlogItemWidget extends ConsumerWidget {
  const _NaverBlogItemWidget({
    Key? key,
    required this.theme,
    required this.title,
    required this.date,
    required this.content,
    required this.bloggerName,
    required this.blogUrl,
  }) : super(key: key);

  final AppTheme theme;
  final String title;
  final String date;
  final String content;
  final String bloggerName;
  final String blogUrl;

  String _formatDate(String dateString) {
    try {
      if (dateString.contains('-')) return dateString.replaceAll('-', '.');
      return dateString;
    } catch (_) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final imageHeight = MediaQuery.of(context).size.height * 0.15;
    const imageWidth = 80.0;

    return GestureDetector(
      onTap: () => launchUrlString(blogUrl),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.color.onSurface,
          borderRadius: theme.shape.lg,
          boxShadow: theme.deco.cardShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildThumbnail(theme, imageWidth, imageHeight),
            SizedBox(width: theme.spacing.medium),
            Expanded(child: _buildTextContent(theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(AppTheme theme, double imageWidth, double imageHeight) {
    return ClipRRect(
      borderRadius: theme.shape.md,
      child: NaverBlogImageViewer(
        blogUrl: blogUrl,
        width: imageWidth,
        height: imageHeight,
        placeholder: _buildPlaceholder(theme, imageWidth, imageHeight),
        errorWidget: _buildErrorWidget(theme, imageWidth, imageHeight),
      ),
    );
  }

  Widget _buildPlaceholder(AppTheme theme, double width, double height) {
    return Container(
      width: width,
      height: height,
      color: theme.color.disabledBackground,
      child: const Center(child: InlineLoadingIndicator()),
    );
  }

  Widget _buildErrorWidget(AppTheme theme, double width, double height) {
    return Container(
      width: width,
      height: height,
      color: theme.color.disabledBackground,
      child: const Icon(Icons.broken_image),
    );
  }

  Widget _buildTextContent(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.typo.subtitle1.copyWith(
            color: theme.color.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: theme.spacing.small),
        Text(
          content,
          style: theme.typo.body1.copyWith(
            color: theme.color.textSecondary,
          ),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: theme.spacing.small),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            _formatDate(date),
            style: theme.typo.body2.copyWith(
              color: theme.color.textSecondary.withValues(alpha: 0.7),
            ),
          ),
        ),
      ],
    );
  }
}

class _BlogItemSkeleton extends StatelessWidget {
  const _BlogItemSkeleton({required this.theme});
  final AppTheme theme;
  @override
  Widget build(BuildContext context) {
    final imageHeight = MediaQuery.of(context).size.height * 0.2;
    const imageWidth = 80.0; // Fixed width

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        borderRadius: theme.shape.lg,
        boxShadow: theme.deco.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: imageWidth,
            height: imageHeight,
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: BorderRadius.circular(theme.shape.radiusMd),
            ),
            child: Center(
              child: Icon(
                Icons.article,
                size: 32,
                color: theme.color.hintBackground,
              ),
            ),
          ),
          SizedBox(width: theme.spacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '블로그 제목이 표시됩니다',
                  style: theme.typo.subtitle2.copyWith(
                    color: theme.color.hintBackground,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: theme.spacing.small),
                Text(
                  '블로그 내용 미리보기가 표시됩니다',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.hintBackground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: theme.spacing.small),
                Text(
                  '블로그 추가 정보가 표시됩니다',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.hintBackground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: theme.spacing.small),
                Text(
                  '더 많은 내용이 여기에',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.hintBackground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: theme.spacing.small),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '2024.01.01',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.hintBackground,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PillFilterDelegate extends SliverPersistentHeaderDelegate {
  final AppTheme theme;
  final List<String> filters;
  final String? selectedKeyword;
  final ValueChanged<String> onKeywordSelected;
  final EdgeInsets pillPadding;
  final double headerExtent;

  _PillFilterDelegate({
    required this.theme,
    required this.filters,
    required this.selectedKeyword,
    required this.onKeywordSelected,
    required this.pillPadding,
    required this.headerExtent,
  });

  @override
  double get minExtent => headerExtent;

  @override
  double get maxExtent => headerExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: theme.color.onSurface,
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.medium,
        vertical: theme.spacing.small,
      ),
      child: Wrap(
        spacing: theme.spacing.small,
        runSpacing: theme.spacing.small,
        children: filters.asMap().entries.map((entry) {
          final index = entry.key;
          final keyword = entry.value;
          final isSelected =
              selectedKeyword == keyword ||
              (selectedKeyword == null && index == 0);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.5),
            child: UnifiedPillWidget.basic(
              text: keyword,
              onTap: () => onKeywordSelected(keyword),
              backgroundColor: isSelected
                  ? theme.color.textPrimary
                  : theme.color.hintBackground,
              textColor: isSelected
                  ? theme.color.surface
                  : theme.color.textSecondary,
              padding: pillPadding,
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  bool shouldRebuild(_PillFilterDelegate oldDelegate) {
    return oldDelegate.theme != theme ||
        oldDelegate.selectedKeyword != selectedKeyword ||
        oldDelegate.filters != filters ||
        oldDelegate.headerExtent != headerExtent ||
        oldDelegate.pillPadding != pillPadding;
  }
}
