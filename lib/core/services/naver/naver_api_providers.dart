import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../utils/remove_html_tags.dart';
import 'naver_models.dart';
import 'naver_api_repository.dart';

part 'naver_api_providers.g.dart';

/// 네이버 블로그 검색 결과의 상태를 관리하는 불변(immutable) 클래스입니다.
///
/// 이 클래스는 현재 로드된 블로그 목록, 페이지 정보, 로딩 상태 등
/// 블로그 검색과 관련된 모든 UI 상태를 포함합니다.
/// `copyWith` 메서드를 통해 상태를 안전하게 업데이트할 수 있습니다.
class BlogListState {
  /// 현재 화면에 표시될 블로그 게시물 목록
  final List<NaverBlogResponseItemModel> items;

  /// 현재 로드된 페이지 번호
  final int currentPage;

  /// 추가 데이터 로딩 중인지 여부
  final bool isLoading;

  /// 더 로드할 데이터가 있는지 여부
  final bool hasMore;

  /// 마지막으로 사용된 검색어
  final String lastQuery;

  /// `BlogListState`의 새 인스턴스를 생성합니다.
  const BlogListState({
    this.items = const [],
    this.currentPage = 1,
    this.isLoading = false,
    this.hasMore = true,
    this.lastQuery = '',
  });

  /// 현재 상태를 복사하여 새로운 `BlogListState` 인스턴스를 생성합니다.
  BlogListState copyWith({
    List<NaverBlogResponseItemModel>? items,
    int? currentPage,
    bool? isLoading,
    bool? hasMore,
    String? lastQuery,
  }) {
    return BlogListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      lastQuery: lastQuery ?? this.lastQuery,
    );
  }
}

/// 네이버 블로그 API와 통신하여 검색 결과를 관리하는 Notifier 프로바이더입니다.
///
/// 이 Notifier는 주어진 검색어(`query`)에 대한 블로그 검색 결과를 비동기적으로 가져오고,
/// 페이지네이션을 통해 추가 데이터를 로드하는 기능을 제공합니다.
/// 상태는 `BlogListState` 객체로 관리되며, UI는 이 상태를 구독하여 업데이트됩니다.
@riverpod
class NaverBlogApi extends _$NaverBlogApi {
  // 한 페이지에 가져올 아이템의 수
  static const int _itemsPerPage = 10;

  /// Notifier가 처음 생성될 때 호출되며, 초기 검색어(`query`)로 첫 페이지 데이터를 가져옵니다.
  @override
  Future<BlogListState> build({required String query}) async {
    final items = await _fetchBlogs(query, 1);
    return BlogListState(
      items: items,
      currentPage: 1,
      isLoading: false,
      hasMore: items.length >= _itemsPerPage,
      lastQuery: query,
    );
  }

  /// 내부적으로 네이버 API를 호출하여 블로그 데이터를 가져오는 private 메서드입니다.
  Future<List<NaverBlogResponseItemModel>> _fetchBlogs(
    String query,
    int page,
  ) async {
    final repository = ref.watch(naverBlogRepositoryProvider);
    final model = NaverBlogRequestModel(
      query: query,
      display: _itemsPerPage,
      start: (page - 1) * _itemsPerPage + 1,
      sort: 'sim', // 정확도순으로 정렬
    );

    final items = await repository.getNaverData(model: model);
    // HTML 태그를 제거하고 날짜 형식을 변환하는 등 데이터를 가공합니다.
    return items.map((e) {
      return NaverBlogResponseItemModel(
        title: removeHtmlTags(e.title),
        link: e.link,
        description: removeHtmlTags(e.description),
        bloggername: e.bloggername,
        bloggerlink: e.bloggerlink,
        postdate: formatDateString(e.postdate),
      );
    }).toList();
  }

  /// 다음 페이지의 블로그 데이터를 로드하여 현재 목록에 추가합니다.
  ///
  /// 현재 로딩 중이거나 더 이상 데이터가 없을 경우 아무 작업도 수행하지 않습니다.
  Future<void> loadNextPage() async {
    final currentState = state.valueOrNull;
    if (currentState == null ||
        currentState.isLoading ||
        !currentState.hasMore) {
      return;
    }

    // 상태를 로딩 중으로 변경하여 중복 요청을 방지합니다.
    state = AsyncData(currentState.copyWith(isLoading: true));

    try {
      final nextPage = currentState.currentPage + 1;
      final newItems = await _fetchBlogs(currentState.lastQuery, nextPage);

      // 사용자 경험을 위해 최소 로딩 시간을 보장합니다.
      await Future.delayed(const Duration(milliseconds: 700));

      final allItems = [...currentState.items, ...newItems];

      // 새로운 데이터와 함께 상태를 업데이트합니다.
      state = AsyncData(
        currentState.copyWith(
          items: allItems,
          currentPage: nextPage,
          isLoading: false,
          hasMore: newItems.length >= _itemsPerPage,
        ),
      );
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }

  /// 새로운 검색어로 블로그를 검색하고, 결과를 첫 페이지부터 다시 표시합니다.
  ///
  /// 이전 검색어와 동일한 경우 중복 검색을 방지하기 위해 아무 작업도 수행하지 않습니다.
  Future<void> searchWithNewQuery(String newQuery) async {
    if (newQuery == state.valueOrNull?.lastQuery) return;

    // 새로운 검색어로 로딩 상태부터 표시하여 스켈레톤이 노출되도록 합니다.
    state = const AsyncLoading();

    try {
      final items = await _fetchBlogs(newQuery, 1);
      // 검색 결과를 새로운 상태로 업데이트합니다.
      state = AsyncData(
        BlogListState(
          items: items,
          currentPage: 1,
          isLoading: false,
          hasMore: items.length >= _itemsPerPage,
          lastQuery: newQuery,
        ),
      );
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }
}

// fetchMoreProvider는 더 이상 필요하지 않습니다.
// 로딩 상태는 BlogListState.isLoading으로 관리됩니다.
