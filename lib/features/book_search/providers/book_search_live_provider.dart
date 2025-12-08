import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/exceptions/app_exception.dart';
import '../data/models/naver_book_models.dart';
import 'book_search_providers.dart';

part 'book_search_live_provider.g.dart';

const _pageSize = 40;

enum BookSearchLiveStatus { idle, loading, success, failure }

class BookSearchLiveState {
  const BookSearchLiveState({
    this.status = BookSearchLiveStatus.idle,
    this.query = '',
    this.items = const [],
    this.isLoadingMore = false,
    this.hasMore = false,
    this.total = 0,
    this.error,
  });

  final BookSearchLiveStatus status;
  final String query;
  final List<NaverBookItemModel> items;
  final bool isLoadingMore;
  final bool hasMore;
  final int total;
  final AppException? error;

  bool get isIdle => status == BookSearchLiveStatus.idle;
  bool get isLoading => status == BookSearchLiveStatus.loading;
  bool get isSuccess => status == BookSearchLiveStatus.success;
  bool get isFailure => status == BookSearchLiveStatus.failure;

  BookSearchLiveState copyWith({
    BookSearchLiveStatus? status,
    String? query,
    List<NaverBookItemModel>? items,
    bool? isLoadingMore,
    bool? hasMore,
    int? total,
    AppException? error,
    bool clearError = false,
  }) {
    return BookSearchLiveState(
      status: status ?? this.status,
      query: query ?? this.query,
      items: items ?? this.items,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      total: total ?? this.total,
      error: clearError ? null : error ?? this.error,
    );
  }
}

@riverpod
class BookSearchLive extends _$BookSearchLive {
  Completer<void>? _ongoingSearch;

  @override
  BookSearchLiveState build({String initialQuery = ''}) {
    if (initialQuery.trim().isNotEmpty) {
      Future.microtask(() => search(initialQuery));
    }
    ref.onDispose(() {
      _ongoingSearch?.complete();
      _ongoingSearch = null;
    });
    return BookSearchLiveState(query: initialQuery);
  }

  Future<void> search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      _ongoingSearch?.complete();
      _ongoingSearch = null;
      state = const BookSearchLiveState();
      return;
    }

    if (_ongoingSearch != null && !_ongoingSearch!.isCompleted) {
      await _ongoingSearch!.future;
    }

    final completer = Completer<void>();
    _ongoingSearch = completer;

    state = state.copyWith(
      status: BookSearchLiveStatus.loading,
      query: query,
      items: const [],
      hasMore: false,
      total: 0,
      clearError: true,
    );

    try {
      ref.read(bookSearchQueryProvider.notifier).update(query);

      final result = await ref
          .read(
            bookSearchResultsProvider(
              query: query,
              display: _pageSize,
              start: 1,
            ).future,
          );

      final items = List<NaverBookItemModel>.from(result.items);
      final hasMore = result.total > items.length;

      state = state.copyWith(
        status: BookSearchLiveStatus.success,
        items: items,
        hasMore: hasMore,
        total: result.total,
        clearError: true,
      );
    } catch (error, stackTrace) {
      state = state.copyWith(
        status: BookSearchLiveStatus.failure,
        items: const [],
        hasMore: false,
        total: 0,
        error: AppException(
          '책 검색에 실패했습니다',
          error: error,
          stackTrace: stackTrace,
        ),
      );
    } finally {
      completer.complete();
    }
  }

  Future<void> loadMore() async {
    if (!state.isSuccess || state.isLoadingMore || !state.hasMore) {
      return;
    }

    state = state.copyWith(
      isLoadingMore: true,
      clearError: true,
    );

    try {
      final result = await ref
          .read(
            bookSearchResultsProvider(
              query: state.query,
              display: _pageSize,
              start: state.items.length + 1,
            ).future,
          );

      final newItems = result.items.where(
        (incoming) => !state.items.any((existing) => existing.isbn == incoming.isbn),
      );

      final merged = List<NaverBookItemModel>.from(state.items)
        ..addAll(newItems);
      final hasMore = result.total > merged.length;

      state = state.copyWith(
        items: merged,
        hasMore: hasMore,
        total: result.total,
        isLoadingMore: false,
        clearError: true,
      );
    } catch (error, stackTrace) {
      state = state.copyWith(
        isLoadingMore: false,
        error: AppException(
          '추가 검색에 실패했습니다',
          error: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  void clear() {
    ref.read(bookSearchQueryProvider.notifier).clear();
    state = const BookSearchLiveState();
  }
}
