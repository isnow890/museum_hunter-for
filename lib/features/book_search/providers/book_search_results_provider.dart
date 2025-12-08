import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/exceptions/app_exception.dart';
import '../data/models/naver_book_models.dart';
import 'book_search_providers.dart';

part 'book_search_results_provider.g.dart';

const _pageSize = 40;

enum BookSearchResultsStatus { idle, loading, success, failure }

class BookSearchResultsState {
  const BookSearchResultsState({
    this.status = BookSearchResultsStatus.idle,
    this.query = '',
    this.items = const [],
    this.isLoadingMore = false,
    this.hasMore = false,
    this.total = 0,
    this.error,
  });

  final BookSearchResultsStatus status;
  final String query;
  final List<NaverBookItemModel> items;
  final bool isLoadingMore;
  final bool hasMore;
  final int total;
  final AppException? error;

  bool get isIdle => status == BookSearchResultsStatus.idle;
  bool get isLoading => status == BookSearchResultsStatus.loading;
  bool get isSuccess => status == BookSearchResultsStatus.success;
  bool get isFailure => status == BookSearchResultsStatus.failure;

  BookSearchResultsState copyWith({
    BookSearchResultsStatus? status,
    String? query,
    List<NaverBookItemModel>? items,
    bool? isLoadingMore,
    bool? hasMore,
    int? total,
    AppException? error,
    bool clearError = false,
  }) {
    return BookSearchResultsState(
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
class BookSearchResultsFlow extends _$BookSearchResultsFlow {
  Completer<void>? _currentOperation;

  @override
  BookSearchResultsState build({String initialQuery = ''}) {
    if (initialQuery.trim().isNotEmpty) {
      Future.microtask(() => search(initialQuery));
    }

    ref.onDispose(() {
      if (_currentOperation != null && !_currentOperation!.isCompleted) {
        _currentOperation!.complete();
      }
      _currentOperation = null;
    });

    return BookSearchResultsState(query: initialQuery);
  }

  Future<void> search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      if (_currentOperation != null && !_currentOperation!.isCompleted) {
        _currentOperation!.complete();
      }
      _currentOperation = null;
      state = const BookSearchResultsState();
      return;
    }

    if (_currentOperation != null && !_currentOperation!.isCompleted) {
      await _currentOperation!.future;
    }

    final completer = Completer<void>();
    _currentOperation = completer;

    state = state.copyWith(
      status: BookSearchResultsStatus.loading,
      query: query,
      items: const [],
      hasMore: false,
      total: 0,
      clearError: true,
    );

    try {
      final response = await ref.read(
        bookSearchResultsProvider(
          query: query,
          display: _pageSize,
          start: 1,
        ).future,
      );

      final items = List<NaverBookItemModel>.from(response.items);
      final hasMore = response.total > items.length;

      state = state.copyWith(
        status: BookSearchResultsStatus.success,
        items: items,
        hasMore: hasMore,
        total: response.total,
        clearError: true,
      );
    } catch (error, stackTrace) {
      state = state.copyWith(
        status: BookSearchResultsStatus.failure,
        items: const [],
        hasMore: false,
        total: 0,
        error: AppException(
          '검색 결과를 불러오지 못했습니다',
          error: error,
          stackTrace: stackTrace,
        ),
      );
    } finally {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  }

  Future<void> loadMore() async {
    if (!state.isSuccess || state.isLoadingMore || !state.hasMore) {
      return;
    }

    state = state.copyWith(isLoadingMore: true, clearError: true);

    try {
      final response = await ref.read(
        bookSearchResultsProvider(
          query: state.query,
          display: _pageSize,
          start: state.items.length + 1,
        ).future,
      );

      final newItems = response.items.where(
        (incoming) =>
            !state.items.any((existing) => existing.isbn == incoming.isbn),
      );

      final merged = List<NaverBookItemModel>.from(state.items)
        ..addAll(newItems);
      final hasMore = response.total > merged.length;

      state = state.copyWith(
        items: merged,
        hasMore: hasMore,
        total: response.total,
        isLoadingMore: false,
        clearError: true,
      );
    } catch (error, stackTrace) {
      state = state.copyWith(
        isLoadingMore: false,
        error: AppException(
          '추가 결과를 불러오지 못했습니다',
          error: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  void clear() {
    state = const BookSearchResultsState();
  }
}
