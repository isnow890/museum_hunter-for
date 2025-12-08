import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/screens/login_screen.dart';
import '../../../features/common/screens/splash_screen.dart';
import '../../../features/common/screens/webpage_view_screen.dart';
import '../../../features/common/screens/root_screen.dart';
import '../../../features/details/screens/details_screen.dart';
import '../../../features/details/screens/street_view_screen.dart';
import '../../../features/finder/screens/search_places_screen.dart';
import '../../../features/finder/screens/finder_screen.dart';
import '../../../features/home/screens/home_screen.dart';
import '../../../features/book_search/screens/book_search_home_screen.dart';
import '../../../features/book_search/screens/book_search_live_screen.dart';
import '../../../features/book_search/screens/book_search_results_screen.dart';
import '../../../features/book_search/screens/book_detail_screen.dart';
import '../../../features/book_search/screens/barcode_scan_screen.dart';
import '../../../features/book_search/screens/book_cover_capture_screen.dart';
import '../../../features/book_search/screens/recent_books_all_screen.dart';
import '../../../features/book_search/screens/favorite_books_all_screen.dart';
import '../../../features/library/screens/library_map_screen.dart';
import '../../../features/library/screens/library_detail_screen.dart';
import '../../../features/book_search/data/models/naver_book_models.dart';
import '../../../features/library/data/models/library_book_info_model.dart';
import '../../../features/library/popular/screens/library_popular_books_screen.dart';
import '../../../features/home/screens/notification_screen.dart';
import '../../../features/home/screens/favorite_screen.dart';
import '../../../features/mypage/screens/my_page_screen.dart';
import '../../../features/mypage/screens/notice_screen.dart';
import '../../../features/common/onboarding/screens/onboarding_screen.dart';
import '../../../features/favorites/screens/favorites_list_screen.dart';
import '../../../features/visited/screens/visited_places_screen.dart';
import '../../../features/mypage/screens/child_profile_input_screen.dart';
import '../../../features/mypage/models/child_profile.dart';
import '../../ui/custom_image_viewer.dart';
import '../../models/selected_images_model.dart';
import '../providers/route_provider.dart' show rootNavigatorKey;
import '../../../features/tourism/screens/tourism_detail_screen.dart';
import '../../../features/tourism/screens/tourism_list_screen.dart';
import '../../ui/layouts/default_layout.dart';

// Shell route navigator key
final GlobalKey<NavigatorState> shellNavigatorKey = GlobalKey<NavigatorState>();

List<RouteBase> get baseRoutes => [
  GoRoute(
    path: '/onboarding',
    parentNavigatorKey: rootNavigatorKey,
    name: OnboardingScreen.routeName,
    pageBuilder: (context, state) {
      // showPermissionDialog 쿼리 파라미터로 전달 (기본값: false)
      final showPermissionDialog =
          state.uri.queryParameters['showPermissionDialog'] == 'true';
      return NoTransitionPage(
        child: OnboardingScreen(showPermissionDialog: showPermissionDialog),
      );
    },
  ),
  GoRoute(
    path: '/book-search/detail',
    parentNavigatorKey: rootNavigatorKey,
    name: BookDetailScreen.routeName,
    pageBuilder: (context, state) {
      NaverBookItemModel? book;
      if (state.extra != null) {
        if (state.extra is NaverBookItemModel) {
          book = state.extra as NaverBookItemModel;
        } else if (state.extra is Map<String, dynamic>) {
          try {
            book = NaverBookItemModel.fromJson(
              state.extra as Map<String, dynamic>,
            );
          } catch (e) {
            book = null;
          }
        }
      }
      if (book == null) {
        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: const BookSearchHomeScreen(),
        );
      }
      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: BookDetailScreen(initialBook: book),
      );
    },
  ),
  GoRoute(
    path: '/book-search',
    parentNavigatorKey: rootNavigatorKey,
    name: BookSearchHomeScreen.routeName,
    pageBuilder: (context, state) => buildPageWithDefaultTransition(
      context: context,
      state: state,
      child: const BookSearchHomeScreen(),
    ),
  ),
  GoRoute(
    path: '/book-search/live',
    parentNavigatorKey: rootNavigatorKey,
    name: BookSearchLiveScreen.routeName,
    pageBuilder: (context, state) {
      final initialQuery = state.uri.queryParameters['query'] ?? '';
      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: BookSearchLiveScreen(initialQuery: initialQuery),
      );
    },
  ),
  GoRoute(
    path: '/book-search/results',
    parentNavigatorKey: rootNavigatorKey,
    name: BookSearchResultsScreen.routeName,
    pageBuilder: (context, state) {
      final query = state.uri.queryParameters['query'] ?? '';
      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: BookSearchResultsScreen(query: query),
      );
    },
  ),
  GoRoute(
    path: '/book-search/barcode',
    parentNavigatorKey: rootNavigatorKey,
    name: BarcodeScanScreen.routeName,
    pageBuilder: (context, state) => buildPageWithDefaultTransition(
      context: context,
      state: state,
      child: const BarcodeScanScreen(),
    ),
  ),
  GoRoute(
    path: '/book-search/cover',
    parentNavigatorKey: rootNavigatorKey,
    name: BookCoverCaptureScreen.routeName,
    pageBuilder: (context, state) => buildPageWithDefaultTransition(
      context: context,
      state: state,
      child: const BookCoverCaptureScreen(),
    ),
  ),
  GoRoute(
    path: '/book-search/recent-all',
    parentNavigatorKey: rootNavigatorKey,
    name: RecentBooksAllScreen.routeName,
    pageBuilder: (context, state) => buildPageWithDefaultTransition(
      context: context,
      state: state,
      child: const RecentBooksAllScreen(),
    ),
  ),
  GoRoute(
    path: '/book-search/favorite-all',
    parentNavigatorKey: rootNavigatorKey,
    name: FavoriteBooksAllScreen.routeName,
    pageBuilder: (context, state) => buildPageWithDefaultTransition(
      context: context,
      state: state,
      child: const FavoriteBooksAllScreen(),
    ),
  ),
  GoRoute(
    path: '/library-map',
    parentNavigatorKey: rootNavigatorKey,
    name: LibraryMapScreen.routeName,
    pageBuilder: (context, state) {
      final extra = state.extra as Map<String, dynamic>?;
      if (extra == null) {
        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: const BookSearchHomeScreen(),
        );
      }
      final libraries = extra['libraries'] as List<LibraryBookInfoModel>;
      final isbn = extra['isbn'] as String;
      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: LibraryMapScreen(libraries: libraries, isbn: isbn),
      );
    },
  ),
  GoRoute(
    path: '/library-detail',
    parentNavigatorKey: rootNavigatorKey,
    name: LibraryDetailScreen.routeName,
    pageBuilder: (context, state) {
      final library = state.extra as LibraryBookInfoModel?;
      if (library == null) {
        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: const BookSearchHomeScreen(),
        );
      }
      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: LibraryDetailScreen(library: library),
      );
    },
  ),
  GoRoute(
    path: '/library-popular',
    parentNavigatorKey: rootNavigatorKey,
    name: LibraryPopularBooksScreen.routeName,
    pageBuilder: (context, state) {
      final library = state.extra as LibraryBookInfoModel?;
      if (library == null) {
        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: const BookSearchHomeScreen(),
        );
      }
      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: LibraryPopularBooksScreen(library: library),
      );
    },
  ),
  GoRoute(
    path: '/tourism/detail',
    parentNavigatorKey: rootNavigatorKey,
    name: TourismDetailScreen.routeName,
    pageBuilder: (context, state) {
      final contentId = state.uri.queryParameters['contentId'];
      final contentTypeId = state.uri.queryParameters['contentTypeId'];

      if (contentId == null || contentTypeId == null) {
        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: const _InvalidTourismDetailScreen(),
        );
      }

      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: TourismDetailScreen(
          contentId: contentId,
          contentTypeId: contentTypeId,
        ),
      );
    },
  ),
  GoRoute(
    path: '/tourism/list',
    parentNavigatorKey: rootNavigatorKey,
    name: TourismListScreen.routeName,
    pageBuilder: (context, state) {
      final typeParam = state.uri.queryParameters['type'];
      final listType = tourismListTypeFromQuery(typeParam);

      final latParam = state.uri.queryParameters['latitude'];
      final lngParam = state.uri.queryParameters['longitude'];
      final baseLocationName = state.uri.queryParameters['baseLocationName'];

      final latitude = latParam != null ? double.tryParse(latParam) : null;
      final longitude = lngParam != null ? double.tryParse(lngParam) : null;

      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: TourismListScreen(
          type: listType,
          latitude: latitude,
          longitude: longitude,
          baseLocationName: baseLocationName,
        ),
      );
    },
  ),
  GoRoute(
    path: '/splash',
    parentNavigatorKey: rootNavigatorKey,
    name: SplashScreen.routeName,
    pageBuilder: (context, state) =>
        const NoTransitionPage(child: SplashScreen()),
  ),
  GoRoute(
    path: '/details/:placeNo',
    parentNavigatorKey: rootNavigatorKey,
    name: DetailsScreen.routeName,
    pageBuilder: (context, state) {
      final placeNo = state.pathParameters['placeNo']!;
      final initialTabIndex =
          int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;
      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: DetailsScreen(
          placeNo: int.parse(placeNo),
          initialTabIndex: initialTabIndex,
        ),
      );
    },
  ),
  GoRoute(
    path: '/street_view',
    parentNavigatorKey: rootNavigatorKey,
    name: StreetViewScreen.routeName,
    pageBuilder: (context, state) {
      final latitude = double.parse(state.uri.queryParameters['latitude']!);
      final longitude = double.parse(state.uri.queryParameters['longitude']!);
      final placeName = state.uri.queryParameters['placeName'] ?? '장소';

      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: StreetViewScreen(
          latitude: latitude,
          longitude: longitude,
          placeName: placeName,
        ),
      );
    },
  ),
  GoRoute(
    path: '/login',
    parentNavigatorKey: rootNavigatorKey,
    name: LoginScreen.routeName,
    pageBuilder: (context, state) =>
        const NoTransitionPage(child: LoginScreen()),
  ),
  GoRoute(
    path: '/search-places',
    parentNavigatorKey: rootNavigatorKey,
    name: SearchPlacesScreen.routeName,
    pageBuilder: (context, state) {
      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: const SearchPlacesScreen(),
      );
    },
  ),
  GoRoute(
    path: '/web',
    parentNavigatorKey: rootNavigatorKey,
    name: WebPageViewScreen.routeName,
    pageBuilder: (context, state) {
      String title = state.uri.queryParameters['title'].toString();
      String url = state.uri.queryParameters['url'].toString();

      return NoTransitionPage(
        child: WebPageViewScreen(title: title, url: url),
      );
    },
  ),
  GoRoute(
    path: '/image_viewer',
    parentNavigatorKey: rootNavigatorKey,
    name: CustomImageViewer.routeName,
    pageBuilder: (context, state) {
      return buildPageWithDefaultTransition<void>(
        context: context,
        state: state,
        child: CustomImageViewer(
          images: state.extra as List<SelectedImagesModel>,
          initialIndex: 0,
        ),
      );
    },
  ),
  GoRoute(
    path: '/notification',
    parentNavigatorKey: rootNavigatorKey,
    name: NotificationScreen.routeName,
    pageBuilder: (context, state) {
      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: NotificationScreen(),
      );
    },
  ),
  GoRoute(
    path: '/favorite',
    parentNavigatorKey: rootNavigatorKey,
    name: FavoriteScreen.routeName,
    pageBuilder: (context, state) => buildPageWithDefaultTransition(
      context: context,
      state: state,
      child: const FavoriteScreen(),
    ),
  ),
  GoRoute(
    path: '/notice',
    parentNavigatorKey: rootNavigatorKey,
    name: NoticeScreen.routeName,
    pageBuilder: (context, state) {
      final noticeId = int.tryParse(state.uri.queryParameters['id'] ?? '');
      return buildPageWithDefaultTransition(
        context: context,
        state: state,
        child: NoticeScreen(expandedNoticeId: noticeId),
      );
    },
  ),
  GoRoute(
    path: '/favorites',
    parentNavigatorKey: rootNavigatorKey,
    name: FavoritesListScreen.routeName,
    pageBuilder: (context, state) => buildPageWithDefaultTransition(
      context: context,
      state: state,
      child: const FavoritesListScreen(),
    ),
  ),
  GoRoute(
    path: '/visited',
    parentNavigatorKey: rootNavigatorKey,
    name: VisitedPlacesScreen.routeName,
    pageBuilder: (context, state) => buildPageWithDefaultTransition(
      context: context,
      state: state,
      child: const VisitedPlacesScreen(),
    ),
  ),
  GoRoute(
    path: '/child_profile_input',
    parentNavigatorKey: rootNavigatorKey,
    name: ChildProfileInputScreen.routeName,
    pageBuilder: (context, state) {
      // 쿼리 파라미터에서 isMultipleRegistrationMode 확인
      final isMultipleModeFromQuery =
          state.uri.queryParameters['isMultipleRegistrationMode'] == 'true';

      // extra가 Map인 경우와 ChildProfile인 경우를 모두 처리
      if (state.extra is Map<String, dynamic>) {
        final extra = state.extra as Map<String, dynamic>;
        final childProfile = extra['childProfile'] as ChildProfile?;
        final isMultipleMode =
            extra['isMultipleRegistrationMode'] as bool? ??
            isMultipleModeFromQuery;

        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: ChildProfileInputScreen(
            childProfile: childProfile,
            isMultipleRegistrationMode: isMultipleMode,
          ),
        );
      } else {
        // 기존 호환성을 위해 ChildProfile만 전달된 경우 처리
        final childProfile = state.extra as ChildProfile?;
        return buildPageWithDefaultTransition(
          context: context,
          state: state,
          child: ChildProfileInputScreen(
            childProfile: childProfile,
            isMultipleRegistrationMode: isMultipleModeFromQuery,
          ),
        );
      }
    },
  ),
  // Main Shell Route with bottom navigation
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) {
      return RootScreen(navigationShell: navigationShell);
    },
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/',
            name: HomeScreen.routeName,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/finder',
            name: FinderScreen.routeName,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: FinderScreen()),
          ),
        ],
      ),
      // BookSearch 탭 전용 브랜치 (탭 인덱스: 2)
      // Note: 상단의 루트 라우트 '/book-search'는 딥링크/외부 진입용으로 유지합니다.
      // 탭 전환은 ShellRoute 내의 별도 경로('/book-search-tab')를 통해 상태 보존합니다.
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/book-search-tab',
            name: 'bookSearchTab',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: BookSearchHomeScreen()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/my_page',
            name: MyPageScreen.routeName,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MyPageScreen()),
          ),
        ],
      ),
    ],
  ),
];

class _InvalidTourismDetailScreen extends StatelessWidget {
  const _InvalidTourismDetailScreen();

  @override
  Widget build(BuildContext context) {
    return DefaultLayout.noAppBar(
      child: const Center(child: Text('유효하지 않은 요청입니다.')),
    );
  }
}

CustomTransitionPage buildPageWithDefaultTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.ease;
      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}
