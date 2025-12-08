import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/layouts/common_sliver_app_bar.dart';
import '../../../core/ui/delegates/common_sliver_app_bar_delegate.dart';
import '../../../core/ui/widgets/keep_alive_wrapper.dart';
import '../../places/providers/place_providers.dart';
import '../../common/widgets/async_value_widget.dart';
import '../../places/models/places.dart';
import 'widgets/basic_info_tab.dart';
import 'widgets/nearby_places/nearby_places_info_tab.dart';
import '../../insights/screens/ai_analysis_tab.dart';
import 'widgets/naver_blog_tab.dart';
import 'widgets/details_screen_skeleton.dart';
import 'widgets/detail_actions.dart';
import '../../../core/ui/widgets/common_tab_bar.dart';
import 'helpers/tab_helper.dart';

const List<String> _blogFilters = [
  '⭐ 방문후기',
  '🅿️ 주차정보',
  '🍽️ 맛집',
  '📖 프로그램',
  '📅 예약필요',
  '👶 수유실',
  '💰 입장료',
];

class DetailsScreen extends ConsumerStatefulWidget {
  static const routeName = 'details';

  final int placeNo;
  final int initialTabIndex;

  const DetailsScreen({
    super.key,
    required this.placeNo,
    this.initialTabIndex = 0,
  });

  @override
  ConsumerState<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends ConsumerState<DetailsScreen>
    with SingleTickerProviderStateMixin {
  late final ScrollController _nestedScrollController;
  late TabController _tabController;
  bool _isTabControllerInitialized = false;
  List<Widget>? _cachedTabChildren;
  int? _cachedPlaceNo;

  @override
  void initState() {
    super.initState();
    _nestedScrollController = ScrollController();

    // 조회수 업데이트는 백그라운드에서 비동기로 처리 (애니메이션 끊김 방지)
    Future.microtask(() {
      if (!mounted) return;
      ref.read(onePlaceInfoProvider(placeNo: widget.placeNo, readCount: true));
    });
  }

  @override
  void dispose() {
    if (_isTabControllerInitialized) {
      _tabController.removeListener(_handleTabChange);
      _tabController.dispose();
    }
    _nestedScrollController.dispose();
    super.dispose();
  }

  void _initializeTabController(int length, int initialIndex) {
    if (_isTabControllerInitialized) return;

    _tabController = TabController(
      length: length,
      initialIndex: initialIndex,
      vsync: this,
    );
    _tabController.addListener(_handleTabChange);
    _isTabControllerInitialized = true;
  }

  void _handleTabChange() {
    if (!_isTabControllerInitialized) return;

    // 블로그 탭이면 스크롤 최상단으로
    if (_tabController.index == TabHelper.blogTabIndex) {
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
    // 캐시된 데이터만 읽기 (조회수 업데이트는 initState에서 백그라운드 처리)
    final place = ref.watch(
      onePlaceInfoProvider(placeNo: widget.placeNo, readCount: false),
    );

    return AsyncValueWidget<FetchPlacesResponse?>(
      value: place,
      dataBuilder: (data) {
        if (data == null) {
          return const DetailsScreenSkeleton();
        }

        final isLibrary = TabHelper.isLibrary(data.placeType);
        final tabs = TabHelper.buildTabs(isLibrary);
        final initialIndex = TabHelper.getValidInitialIndex(
          widget.initialTabIndex,
          tabs.length,
          isLibrary,
        );

        // TabController 초기화 (한 번만)
        _initializeTabController(tabs.length, initialIndex);

        return DefaultLayout(
          layout: LayoutConfig(backgroundColor: theme.color.onSurface),
          child: NestedScrollView(
            controller: _nestedScrollController,
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                CommonSliverAppBar(
                  title: data.placeName,
                  actions: isLibrary
                      ? null
                      : [
                          DetailActions(
                            placeNo: widget.placeNo,
                            serverIsFavorite: data.isFavorite,
                            serverIsVisited: data.isVisited,
                          ),
                        ],
                ),
                SliverPersistentHeader(
                  delegate: CommonSliverAppBarDelegate(
                    CommonTabBar(controller: _tabController, tabs: tabs),
                    theme.color.onSurface,
                  ),
                  pinned: true,
                  floating: false,
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(), // 스와이프 비활성화
              children: _buildCachedTabChildren(tabs.length, isLibrary, data),
            ),
          ),
        );
      },
      onRetry: () {
        ref.invalidate(
          onePlaceInfoProvider(placeNo: widget.placeNo, readCount: false),
        );
      },
      loading: const DetailsScreenSkeleton(),
    );
  }

  List<Widget> _buildCachedTabChildren(
    int length,
    bool isLibrary,
    FetchPlacesResponse data,
  ) {
    // placeNo가 변경되면 캐시 초기화
    if (_cachedPlaceNo != data.placeNo) {
      _cachedPlaceNo = data.placeNo;
      _cachedTabChildren = null;
    }

    // 캐시된 children이 있으면 재사용
    if (_cachedTabChildren != null) {
      return _cachedTabChildren!;
    }

    // 새로운 children 생성 및 캐시
    _cachedTabChildren = List.generate(
      length,
      (index) => KeepAliveWrapper(
        child: _buildTabContent(index: index, isLibrary: isLibrary, data: data),
      ),
    );

    return _cachedTabChildren!;
  }

  Widget _buildTabContent({
    required int index,
    required bool isLibrary,
    required FetchPlacesResponse data,
  }) {
    // 모든 탭을 처음부터 렌더링 (KeepAlive로 상태 유지)
    if (index == 0) {
      return BasicInfoTab(model: data);
    }

    if (index == TabHelper.blogTabIndex) {
      return NaverBlogTab(
        key: ValueKey('blog_tab_${data.placeNo}'),
        placeName: data.placeName,
        filters: _blogFilters,
      );
    }

    final hasAiTab = !isLibrary;
    final aiTabIndex = hasAiTab ? 2 : -1;

    if (hasAiTab && index == aiTabIndex) {
      return AiAnalysisTab(
        key: ValueKey('ai_tab_${data.placeNo}'),
        placeNo: data.placeNo,
      );
    }

    return NearbyPlacesInfoTab(
      key: ValueKey('nearby_tab_${data.placeNo}'),
      model: data,
    );
  }
}
