import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../../core/services/permission/permission_types.dart';
import '../../../core/ui/dialogs/permission_dialogs.dart';
import '../../map/widgets/integrated_map.dart';
import '../../region/widgets/region_selector_widget.dart';
// import '../providers/selected_region_notifier_provider.dart';
import '../providers/marker_loading_provider.dart';
import 'widgets/marker_loading_overlay.dart';
import 'search_places_screen.dart';
import '../../../gen/assets.gen.dart';

class FinderScreen extends ConsumerStatefulWidget {
  const FinderScreen({super.key});

  static String get routeName => 'finder';

  @override
  ConsumerState<FinderScreen> createState() => _FinderScreenState();
}

class _FinderScreenState extends ConsumerState<FinderScreen> {
  @override
  void initState() {
    super.initState();

    // 화면이 처음 로드될 때 위치 권한 체크
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _checkLocationPermissionOnInit();
      }
    });
  }

  /// 초기화시 위치 권한 체크 및 다이얼로그 표시
  Future<void> _checkLocationPermissionOnInit() async {
    try {
      final locationStatus = await Permission.location.status;

      if (locationStatus != PermissionStatus.granted && mounted) {
        // 위치 권한이 없으면 다이얼로그 표시
        final granted = await requestPermissionWithDialog(
          context: context,
          ref: ref,
          permissionType: AppPermissionType.location,
        );

        if (granted) {
          // 권한 허용 후 위치 새로고침만 실행
          if (mounted) {
            await ref
                .read(myLocationNotifierProvider.notifier)
                .refreshAfterPermissionGranted();
            // 지역 갱신은 SelectedRegionNotifier의 위치 변경 리스너가 처리
          }
        } else {
          // 권한 거부시에는 기본 좌표로 진행
          debugPrint('위치 권한 거부됨 - 기본 좌표 사용');
        }
      }
    } catch (e) {
      debugPrint('위치 권한 체크 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final markerLoading = ref.watch(markerLoadingNotifierProvider);
    final theme = ref.watch(themeServiceProvider);

    return DefaultLayout(
      appBar: AppBarConfig(
        // canBack: true,
        titleWidget: const RegionSelectorWidget(showIcon: true),
        actions: [
          IconButton(
            onPressed: () => context.pushNamed(SearchPlacesScreen.routeName),
            tooltip: '검색',
            icon: SvgPicture.asset(
              Assets.icons.features.finder.path,
              width: 22,
              height: 22,
              colorFilter: ColorFilter.mode(
                theme.color.textPrimary,
                BlendMode.srcIn,
              ),
            ),
            padding: EdgeInsets.all(theme.spacing.small),
          ),
        ],
      ),
      child: Stack(
        children: [
          const IntegratedMap(isSearchMode: false),
          // 마커 로딩 오버레이만 유지
          if (markerLoading) const MarkerLoadingOverlay(),
        ],
      ),
    );
  }
}
