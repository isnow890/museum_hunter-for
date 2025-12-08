import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/forms/custom_text_form_field.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../core/ui/states/empty_state_widget.dart';
import '../data/models/naver_book_models.dart';
import '../providers/book_search_live_provider.dart';
import '../providers/book_search_providers.dart';
import '../widgets/book_search_history_section.dart';
import '../widgets/book_search_live_result_card.dart';
import 'book_detail_screen.dart';

/// 라이브 검색 화면 (실시간 검색 결과 표시)
class BookSearchLiveScreen extends ConsumerStatefulWidget {
  const BookSearchLiveScreen({super.key, this.initialQuery = ''});

  static const String routeName = 'book-search-live';

  final String initialQuery;

  @override
  ConsumerState<BookSearchLiveScreen> createState() =>
      _BookSearchLiveScreenState();
}

class _BookSearchLiveScreenState extends ConsumerState<BookSearchLiveScreen> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  final ScrollController _scrollController = ScrollController();

  Timer? _debounce;
  bool _showSkeleton = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _focusNode = FocusNode();

    // 자동 포커스
    Future.microtask(() {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });

    // 초기 검색어가 있으면 즉시 검색
    if (widget.initialQuery.isNotEmpty) {
      Future.microtask(() {
        if (!mounted) return;
        ref
            .read(
              bookSearchLiveProvider(
                initialQuery: widget.initialQuery,
              ).notifier,
            )
            .search(widget.initialQuery);
      });
    }

    _controller.addListener(_onQueryChanged);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_onQueryChanged);
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    final query = _controller.text.trim();

    // Show skeleton immediately when user starts typing
    if (query.isNotEmpty && !_showSkeleton) {
      setState(() {
        _showSkeleton = true;
      });
    } else if (query.isEmpty) {
      setState(() {
        _showSkeleton = false;
      });
      ref
          .read(
            bookSearchLiveProvider(initialQuery: widget.initialQuery).notifier,
          )
          .clear();
      return;
    }

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      if (query.isNotEmpty) {
        _performSearch(query);
      }
    });
  }

  void _onScroll() {
    // 키보드 닫기 - 스크롤 시 텍스트 필드 포커스 해제
    if (_focusNode.hasFocus) {
      _focusNode.unfocus();
    }

    final liveState = ref.read(
      bookSearchLiveProvider(initialQuery: widget.initialQuery),
    );
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !liveState.isLoadingMore &&
        liveState.hasMore) {
      _loadMore();
    }
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) return;

    // Hide skeleton when actual search starts
    setState(() {
      _showSkeleton = false;
    });

    await ref
        .read(
          bookSearchLiveProvider(initialQuery: widget.initialQuery).notifier,
        )
        .search(query);
  }

  Future<void> _loadMore() async {
    await ref
        .read(
          bookSearchLiveProvider(initialQuery: widget.initialQuery).notifier,
        )
        .loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final searchQuery = _controller.text.trim();

    // Listen for errors in the search state
    ref.listen<BookSearchLiveState>(
      bookSearchLiveProvider(initialQuery: widget.initialQuery),
      (previous, next) {
        if (next.error != null &&
            next.error != previous?.error &&
            !next.isLoading &&
            next.items.isNotEmpty) {
          showToast(next.error!.message);
        }
      },
    );

    return DefaultLayout.withTitle(
      title: '도서 검색',
      canBack: true,
      layout: LayoutConfig(
        backgroundColor: theme.color.onSurface,
        resizeToAvoidBottomInset: true,
      ),
      child: Column(
        children: [
          // 검색 입력창
          Container(
            padding: EdgeInsets.all(theme.spacing.medium),
            decoration: BoxDecoration(color: theme.color.onSurface),
            child: CustomTextFormField(
              controller: _controller,
              focusNode: _focusNode,
              hintText: '책 제목이나 ISBN을 입력하세요',
              textInputAction: TextInputAction.search,
              clearVisible: true,
              onClear: () {
                _controller.clear();
                setState(() {
                  _showSkeleton = false;
                });
                ref
                    .read(
                      bookSearchLiveProvider(
                        initialQuery: widget.initialQuery,
                      ).notifier,
                    )
                    .clear();
              },
            ),
          ),

          // 검색 결과
          Expanded(child: _buildResultsBody(searchQuery, theme)),
        ],
      ),
    );
  }

  Widget _buildResultsBody(String searchQuery, theme) {
    final liveState = ref.watch(
      bookSearchLiveProvider(initialQuery: widget.initialQuery),
    );

    // 검색어가 비어있는 경우 - 최근 검색어 표시
    if (searchQuery.isEmpty) {
      return GestureDetector(
        onPanUpdate: (details) {
          // 키보드 닫기 - 터치 이동 시 텍스트 필드 포커스 해제
          if (_focusNode.hasFocus) {
            _focusNode.unfocus();
          }
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(theme.spacing.large),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookSearchHistorySection(
                onSelect: (term) {
                  _controller.text = term;
                  _performSearch(term);
                },
              ),
            ],
          ),
        ),
      );
    }

    // Show skeleton immediately when typing (before debounced search)
    if (_showSkeleton) {
      return AppSkeletonizer(
        child: ListView.builder(
          itemCount: 5,
          itemBuilder: (context, index) {
            return BookSearchLiveResultCard(
              book: const NaverBookItemModel(
                title: '책 제목 로딩중입니다',
                author: '저자명',
                publisher: '출판사명',
                image: '',
                isbn: '1234567890123',
              ),
              searchQuery: '',
              onTap: () {},
            );
          },
        ),
      );
    }

    // 로딩 중 - 스켈레톤 표시
    if (liveState.isLoading) {
      return AppSkeletonizer(
        child: ListView.builder(
          itemCount: 5,
          itemBuilder: (context, index) {
            return BookSearchLiveResultCard(
              book: const NaverBookItemModel(
                title: '책 제목 로딩중입니다',
                author: '저자명',
                publisher: '출판사명',
                image: '',
                isbn: '1234567890123',
              ),
              searchQuery: '',
              onTap: () {},
            );
          },
        ),
      );
    }

    if (liveState.isFailure) {
      return EmptyStateWidget(
        message: liveState.error?.message ?? '검색 중 오류가 발생했습니다',
        actionText: '다시 시도',
        onAction: () => _performSearch(searchQuery),
      );
    }

    // 결과가 없는 경우
    if (liveState.items.isEmpty) {
      return const EmptyStateWidget(
        message: '검색 결과가 없습니다',
        description: '다른 검색어를 시도해보세요',
      );
    }

    // 검색 결과 리스트
    return ListView.builder(
      controller: _scrollController,
      itemCount: liveState.items.length + (liveState.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == liveState.items.length) {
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

        final item = liveState.items[index];
        return BookSearchLiveResultCard(
          book: item,
          searchQuery: searchQuery,
          onTap: () async {
            // 검색어를 히스토리에 저장 (상세 화면 이동 전)
            if (searchQuery.isNotEmpty) {
              await ref
                  .read(bookSearchHistoryProvider.notifier)
                  .add(searchQuery);
            }

            if (mounted) {
              context.pushNamed(BookDetailScreen.routeName, extra: item);
            }
          },
        );
      },
    );
  }
}
