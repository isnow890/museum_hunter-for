import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/models/api_response_model.dart';
import '../../../core/storage/local_storage_provider.dart';
import '../../../core/storage/storage_keys.dart';
import '../data/models/data4library_hot_trend_books_model.dart';
import '../data/models/naver_book_models.dart';
import '../data/models/recent_book_model.dart';
import '../data/repositories/data4library_hot_trend_book_repository.dart';
import '../data/repositories/naver_book_repository.dart';

part 'book_search_providers.g.dart';

const _maxHistoryItems = 30;
const _maxRecentItems = 30;

/// 검색어 상태 Provider.
@riverpod
class BookSearchQuery extends _$BookSearchQuery {
  @override
  String build() => '';

  void update(String value) => state = value;

  void clear() => state = '';
}

/// 네이버 책 검색 결과 Provider.
@riverpod
class BookSearchResults extends _$BookSearchResults {
  @override
  Future<NaverBookResponseModel> build({
    required String query,
    int display = 20,
    int start = 1,
    String sort = 'sim',
  }) async {
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      return const NaverBookResponseModel();
    }

    final repository = ref.watch(naverBookApiRepositoryProvider);
    final ApiResponseModel<NaverBookResponseModel> response = await repository
        .searchBooks(
          query: trimmed,
          display: display,
          start: start,
          sort: sort,
        );

    if (!response.isSuccess || response.data == null) {
      throw Exception(response.message ?? '책 검색 중 오류가 발생했습니다.');
    }

    return response.data!;
  }
}

/// 검색 히스토리 Provider.
@riverpod
class BookSearchHistory extends _$BookSearchHistory {
  @override
  Future<List<String>> build() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final history = prefs.getStringList(StorageKeys.bookSearchHistory) ?? <String>[];
    return history;
  }

  Future<void> add(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final prefs = await ref.read(sharedPreferencesProvider.future);
    final current = List<String>.from(state.value ?? const <String>[]);

    current.removeWhere((item) => item == trimmed);
    current.insert(0, trimmed);

    if (current.length > _maxHistoryItems) {
      current.removeRange(_maxHistoryItems, current.length);
    }

    await prefs.setStringList(StorageKeys.bookSearchHistory, current);
    state = AsyncValue.data(current);
  }

  Future<void> remove(String query) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final current = List<String>.from(state.value ?? const <String>[]);
    current.removeWhere((item) => item == query);
    await prefs.setStringList(StorageKeys.bookSearchHistory, current);
    state = AsyncValue.data(current);
  }

  Future<void> clear() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.remove(StorageKeys.bookSearchHistory);
    state = const AsyncValue.data(<String>[]);
  }
}

/// 최근 본 책 Provider.
@riverpod
class RecentBooks extends _$RecentBooks {
  @override
  Future<List<RecentBookEntryModel>> build() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final rawList = prefs.getStringList(StorageKeys.recentBooks) ?? <String>[];

    final items = rawList
        .map((raw) {
          try {
            final map = jsonDecode(raw) as Map<String, dynamic>;
            return RecentBookEntryModel.fromJson(map);
          } catch (e) {
            if (kDebugMode) {
              debugPrint('최근 본 책 파싱 실패: $e');
            }
            return null;
          }
        })
        .whereType<RecentBookEntryModel>()
        .toList();

    return items;
  }

  Future<void> add(NaverBookItemModel book) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final current = List<RecentBookEntryModel>.from(state.value ?? const []);

    final isbn = book.isbn ?? '';
    current.removeWhere(
      (entry) => (entry.book.isbn ?? '') == isbn && isbn.isNotEmpty,
    );

    final entry = RecentBookEntryModel(
      book: book,
      viewedAt: DateTime.now().millisecondsSinceEpoch,
    );

    current.insert(0, entry);

    if (current.length > _maxRecentItems) {
      current.removeRange(_maxRecentItems, current.length);
    }

    final encoded = current
        .map((entry) => jsonEncode(entry.toJson()))
        .toList(growable: false);

    await prefs.setStringList(StorageKeys.recentBooks, encoded);
    state = AsyncValue.data(current);
  }

  Future<void> removeByIsbn(String isbn) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final current = List<RecentBookEntryModel>.from(state.value ?? const []);
    current.removeWhere((entry) => entry.book.isbn == isbn);

    final encoded = current
        .map((entry) => jsonEncode(entry.toJson()))
        .toList(growable: false);

    await prefs.setStringList(StorageKeys.recentBooks, encoded);
    state = AsyncValue.data(current);
  }

  Future<void> clear() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.remove(StorageKeys.recentBooks);
    state = const AsyncValue.data(<RecentBookEntryModel>[]);
  }
}

/// 즐겨찾기 책 Provider.
@riverpod
class FavoriteBooks extends _$FavoriteBooks {
  @override
  Future<List<RecentBookEntryModel>> build() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final rawList = prefs.getStringList(StorageKeys.favoriteBooks) ?? <String>[];

    final items = rawList
        .map((raw) {
          try {
            final map = jsonDecode(raw) as Map<String, dynamic>;
            return RecentBookEntryModel.fromJson(map);
          } catch (e) {
            if (kDebugMode) {
              debugPrint('즐겨찾기 책 파싱 실패: $e');
            }
            return null;
          }
        })
        .whereType<RecentBookEntryModel>()
        .toList();

    return items;
  }

  /// 즐겨찾기 추가
  Future<void> add(NaverBookItemModel book) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final current = List<RecentBookEntryModel>.from(state.value ?? const []);

    final isbn = book.isbn ?? '';

    // 이미 존재하는지 확인
    if (current.any(
      (entry) => (entry.book.isbn ?? '') == isbn && isbn.isNotEmpty,
    )) {
      return;
    }

    final entry = RecentBookEntryModel(
      book: book,
      viewedAt: DateTime.now().millisecondsSinceEpoch,
    );

    current.insert(0, entry);

    final encoded = current
        .map((entry) => jsonEncode(entry.toJson()))
        .toList(growable: false);

    await prefs.setStringList(StorageKeys.favoriteBooks, encoded);
    state = AsyncValue.data(current);
  }

  /// 즐겨찾기 제거
  Future<void> removeByIsbn(String isbn) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final current = List<RecentBookEntryModel>.from(state.value ?? const []);
    current.removeWhere((entry) => entry.book.isbn == isbn);

    final encoded = current
        .map((entry) => jsonEncode(entry.toJson()))
        .toList(growable: false);

    await prefs.setStringList(StorageKeys.favoriteBooks, encoded);
    state = AsyncValue.data(current);
  }

  /// 즐겨찾기 여부 확인
  bool isFavorite(String isbn) {
    final favorites = state.value ?? const [];
    return favorites.any((entry) => entry.book.isbn == isbn);
  }

  /// 전체 삭제
  Future<void> clear() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.remove(StorageKeys.favoriteBooks);
    state = const AsyncValue.data(<RecentBookEntryModel>[]);
  }
}

/// Data4Library 인기 급상승 도서 Provider.
@riverpod
class HotTrendBooks extends _$HotTrendBooks {
  @override
  Future<Data4LibraryHotTrendBooksResult?> build() async {
    final repository = ref.watch(data4LibraryHotTrendBookRepositoryProvider);

    final response = await repository.getHotTrendBooksForToday();
    if (!response.isSuccess || response.data == null) {
      throw Exception(response.message ?? '인기 도서를 불러오지 못했습니다.');
    }

    final results = response.data!.results
        .where((result) => result.books.isNotEmpty)
        .toList();
    if (results.isEmpty) {
      return null;
    }

    DateTime _parseDate(String value) =>
        DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);

    final latest = results.reduce(
      (current, next) => _parseDate(next.date).isAfter(_parseDate(current.date))
          ? next
          : current,
    );

    return latest;
  }
}

/// 상세 화면용 최신 책 데이터 Provider.
@riverpod
class BookDetailInfo extends _$BookDetailInfo {
  @override
  Future<NaverBookItemModel?> build({String? isbn, String? title}) async {
    final repository = ref.watch(naverBookApiRepositoryProvider);
    final query = (isbn ?? '').trim().isNotEmpty
        ? isbn!.trim()
        : (title ?? '').trim();

    if (query.isEmpty) {
      return null;
    }

    final response = await repository.searchBooks(
      query: query,
      display: 1,
      start: 1,
      sort: 'sim',
    );

    if (!response.isSuccess || response.data == null) {
      throw Exception(response.message ?? '책 정보를 불러오는 데 실패했습니다.');
    }

    return response.data!.items.isNotEmpty ? response.data!.items.first : null;
  }
}
