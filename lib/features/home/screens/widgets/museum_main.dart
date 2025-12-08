import '../../../../core/theme/foundation/app_theme.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../region/widgets/region_selector_widget.dart';
import '../../../finder/providers/region_change_notifier_provider.dart';
import '../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../../core/ui/refresh/common_refresh_wrapper.dart';
import 'home_appbar.dart';
import 'filter_widgets.dart';
import '../../../common/widgets/filter_section_widget.dart';
import 'museum_list_view.dart';

class MuseumMain extends ConsumerStatefulWidget {
  const MuseumMain({this.scrollController, super.key});

  /// 스크롤 컨트롤러
  final ScrollController? scrollController;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MuseumMainState();
}

class _MuseumMainState extends ConsumerState<MuseumMain>
    with AutomaticKeepAliveClientMixin {
  late ScrollController _scrollController;
  VoidCallback? _refreshFunction;
  bool _isInitialLoad = true; // 초기 로드 플래그

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();

    // 3초 후 초기 로드 완료로 간주 (초기 위치/지역 설정 완료 대기)
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isInitialLoad = false;
        });
      }
    });
  }

  @override
  void dispose() {
    // 외부에서 주입된 스크롤 컨트롤러가 아닌 경우에만 dispose
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  Future<void> _onRefresh() async {
    if (!mounted) return;

    try {
      debugPrint('🔄 [REFRESH] Starting refresh...');

      // PagingController refresh와 최소 지연을 병렬 실행 (리프레시 느낌 강화)
      await Future.wait([
        Future(() => _refreshFunction?.call()),
        Future.delayed(
          const Duration(milliseconds: 800),
        ), // 지연 시간 증가 (500ms → 800ms)
      ]);

      debugPrint('🎉 [REFRESH] Refresh completed successfully');
    } catch (e) {
      debugPrint('🚫 [REFRESH] 새로고침 실패: $e');
      if (mounted) {
        showAppError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = ref.watch(themeServiceProvider);

    // 지역 변경 완료 시에만 데이터 새로고침 (무한 조회 방지)
    ref.listen(regionChangeProvider, (previous, current) async {
      if (current != null && mounted) {
        debugPrint(
          '🌍 지역 변경 완료 알림 받음: ${current.selectedRegionName} ${current.selectedDistrictName}',
        );

        // 초기 로드 중에는 토스트 표시 안함 (깜빡임 방지)
        if (_isInitialLoad) {
          debugPrint('🌍 초기 로드 중이므로 토스트 생략');
          return;
        }

        // 쓰로틀링: 0.5초 딜레이 추가
        await Future.delayed(const Duration(milliseconds: 500));

        // 토스트 메시지 표시
        if (mounted) {
          final regionName = current.selectedRegionName ?? '';
          final districtName = current.selectedDistrictName ?? '';

          String locationMessage;
          if (regionName.isNotEmpty && districtName.isNotEmpty) {
            locationMessage = '$regionName $districtName 기준 가까운 순으로 정렬되었습니다';
          } else if (regionName.isNotEmpty) {
            locationMessage = '$regionName 기준 가까운 순으로 정렬되었습니다';
          } else {
            // 위치 권한이 없어 기본 좌표를 사용하는 경우
            locationMessage = '위치 권한이 없어 서울 중구 기준으로 정렬되었습니다';
          }

          showToastMessage(context, locationMessage);
        }

        // PagingController가 자동으로 새로고침합니다
      }
    });

    return CommonRefreshWrapper(
      onRefresh: _onRefresh,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          const HomeAppbar(),
          _buildFilterAppBar(theme),
          SliverToBoxAdapter(child: SizedBox(height: theme.spacing.small)),
          SliverMuseumListView(
            onRefreshCallback: (refreshFunction) {
              _refreshFunction = refreshFunction;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterAppBar(AppTheme theme) {
    return SliverAppBar(
      pinned: true,
      primary: false,
      toolbarHeight: kFilterHeaderHeight,
      backgroundColor: theme.color.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      centerTitle: false,
      flexibleSpace: _buildFilterContent(theme),
    );
  }

  Widget _buildFilterContent(AppTheme theme) {
    return Container(
      color: theme.color.onSurface,
      alignment: Alignment.center,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.large,
            vertical: theme.spacing.small,
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              FilterSectionWidget(
                child: RegionSelectorWidget(
                  isSmallTitle: true,
                  showIcon: false,
                ),
              ),
              SizedBox(width: 2),
              FilterOptionsWidget(),
            ],
          ),
        ),
      ),
    );
  }
}

const double kFilterHeaderHeight = 68;
