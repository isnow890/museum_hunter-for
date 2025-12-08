import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../core/ui/states/empty_state_widget.dart';
import '../providers/book_search_providers.dart';
import '../providers/book_search_results_provider.dart';
import '../widgets/book_search_result_card.dart';
import 'book_detail_screen.dart';
import 'book_search_home_screen.dart';

class BookSearchResultsScreen extends ConsumerStatefulWidget {
  const BookSearchResultsScreen({super.key, required this.query});

  static const String routeName = 'book-search-results';

  final String query;

  @override
  ConsumerState<BookSearchResultsScreen> createState() =>
      _BookSearchResultsScreenState();
}

class _BookSearchResultsScreenState
    extends ConsumerState<BookSearchResultsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final initialQuery = _resolvedInitialQuery();
      if (initialQuery.isNotEmpty) {
        ref
            .read(
              bookSearchResultsFlowProvider(
                initialQuery: initialQuery,
              ).notifier,
            )
            .search(initialQuery);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant BookSearchResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query && widget.query.isNotEmpty) {
      ref
          .read(
            bookSearchResultsFlowProvider(initialQuery: widget.query).notifier,
          )
          .search(widget.query);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final query = _resolvedInitialQuery();
      final resultsState = ref.read(
        bookSearchResultsFlowProvider(initialQuery: query),
      );
      if (resultsState.isSuccess &&
          resultsState.hasMore &&
          !resultsState.isLoadingMore) {
        ref
            .read(bookSearchResultsFlowProvider(initialQuery: query).notifier)
            .loadMore();
      }
    }
  }

  String _resolvedInitialQuery() {
    if (widget.query.isNotEmpty) {
      return widget.query;
    }
    return ref.read(bookSearchQueryProvider).trim();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final searchQuery = widget.query.isNotEmpty
        ? widget.query
        : ref.watch(bookSearchQueryProvider);

    return DefaultLayout.withTitle(
      title: '"$searchQuery" 검색 결과',
      canBack: true,
      layout: LayoutConfig(
        backgroundColor: theme.color.onSurface,
        resizeToAvoidBottomInset: true,
      ),
      actions: [
        IconButton(
          onPressed: () => context.goNamed(BookSearchHomeScreen.routeName),
          icon: const Icon(Icons.search),
          tooltip: '새 검색',
        ),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final resultsState = ref.watch(
            bookSearchResultsFlowProvider(initialQuery: searchQuery),
          );

          if (resultsState.isLoading && resultsState.items.isEmpty) {
            return _buildLoadingSkeleton(theme);
          }

          if (resultsState.isFailure && resultsState.items.isEmpty) {
            return EmptyStateWidget(
              message: resultsState.error?.message ?? '검색 결과를 불러오지 못했습니다',
              actionText: '다시 시도',
              onAction: () {
                ref
                    .read(
                      bookSearchResultsFlowProvider(
                        initialQuery: searchQuery,
                      ).notifier,
                    )
                    .search(searchQuery);
              },
            );
          }

          if (resultsState.items.isEmpty) {
            return const EmptyStateWidget(
              message: '검색 결과가 없습니다',
              description: '다른 검색어를 시도해보세요',
            );
          }

          final items = resultsState.items;

          return ListView.separated(
            controller: _scrollController,
            padding: EdgeInsets.all(theme.spacing.large),
            itemCount: items.length + (resultsState.isLoadingMore ? 1 : 0),
            separatorBuilder: (_, __) => SizedBox(height: theme.spacing.medium),
            itemBuilder: (context, index) {
              if (index == items.length) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(theme.spacing.medium),
                    child: const AppLoadingIndicator(
                      type: AppLoadingType.minimal,
                      size: 24,
                      center: false,
                    ),
                  ),
                );
              }

              final item = items[index];
              return BookSearchResultCard(
                book: item,
                onTap: () {
                  context.pushNamed(BookDetailScreen.routeName, extra: item);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLoadingSkeleton(AppTheme theme) {
    return AppSkeletonizer(
      child: ListView.separated(
        padding: EdgeInsets.all(theme.spacing.large),
        itemCount: 10,
        separatorBuilder: (_, __) => SizedBox(height: theme.spacing.medium),
        itemBuilder: (context, index) {
          return Container(
            height: 160,
            decoration: BoxDecoration(
              color: theme.color.cardBackground,
              borderRadius: theme.shape.md,
              border: Border.all(
                color: theme.color.borderColor.withValues(alpha: 0.3),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(theme.spacing.medium),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 책 표지 스켈레톤
                  Container(
                    width: 100,
                    height: 140,
                    decoration: BoxDecoration(
                      color: theme.color.hintBackground,
                      borderRadius: theme.shape.md,
                    ),
                  ),
                  SizedBox(width: theme.spacing.medium),
                  // 텍스트 영역 스켈레톤
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 제목
                        Container(
                          width: double.infinity,
                          height: 20,
                          decoration: BoxDecoration(
                            color: theme.color.hintBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        SizedBox(height: theme.spacing.small),
                        Container(
                          width: double.infinity,
                          height: 20,
                          decoration: BoxDecoration(
                            color: theme.color.hintBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        SizedBox(height: theme.spacing.medium),
                        // 저자
                        Container(
                          width: 150,
                          height: 16,
                          decoration: BoxDecoration(
                            color: theme.color.hintBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        SizedBox(height: theme.spacing.small),
                        // 출판사
                        Container(
                          width: 120,
                          height: 16,
                          decoration: BoxDecoration(
                            color: theme.color.hintBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        SizedBox(height: theme.spacing.small),
                        // 가격/날짜
                        Container(
                          width: 100,
                          height: 14,
                          decoration: BoxDecoration(
                            color: theme.color.hintBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
