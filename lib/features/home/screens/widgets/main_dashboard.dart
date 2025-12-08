import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/refresh/common_refresh_wrapper.dart';
import '../../../../core/services/location/my_location_notifier_provider.dart';
import '../../../auth/providers/global_notifier_provider.dart';
import '../../../auth/repositories/auth_repository.dart';
import '../../../auth/models/auth.dart';
import '../../providers/main_dashboard_refresh_provider.dart';
import 'dashboard_slivers.dart';
import 'home_appbar.dart';

class MainDashboard extends ConsumerStatefulWidget {
  const MainDashboard({this.scrollController, super.key});

  /// 스크롤 컨트롤러
  final ScrollController? scrollController;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MainDashboardState();
}

class _MainDashboardState extends ConsumerState<MainDashboard> {
  /// 내부 스크롤 컨트롤러
  late ScrollController _scrollController;

  ProviderSubscription<AsyncValue<MyLocationState>>? _locationSubscription;

  /// 마지막으로 업데이트한 위치 (중복 API 호출 방지)
  double? _lastSentLatitude;
  double? _lastSentLongitude;

  /// 위치 업데이트 API 호출 중 플래그 (동시 호출 방지)
  bool _isUpdatingLocation = false;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
    _locationSubscription = ref.listenManual<AsyncValue<MyLocationState>>(
      myLocationNotifierProvider,
      (previous, next) => _handleLocationState(next),
    );
    Future.microtask(() {
      if (!mounted) return;
      _handleLocationState(ref.read(myLocationNotifierProvider));
    });
  }

  @override
  void dispose() {
    _locationSubscription?.close();
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _handleLocationState(AsyncValue<MyLocationState> value) {
    value.whenData((locationState) {
      if (locationState.isLocationReady) {
        _updateUserLocationInBackground(locationState);
      }
    });
  }

  Future<void> _updateUserLocationInBackground(
    MyLocationState locationState,
  ) async {
    try {
      // 비로그인 상태면 스킵
      final globalUser = ref.read(globalNotifierProvider);
      if (globalUser == null) return;

      // 이미 업데이트 중이면 스킵 (동시 호출 방지)
      if (_isUpdatingLocation) {
        debugPrint('⏭️ [Dashboard] 위치 업데이트 이미 진행 중, 스킵');
        return;
      }

      final newLatitude = locationState.position.latitude;
      final newLongitude = locationState.position.longitude;

      // 위치가 실제로 변경되었는지 확인 (0.001도 = 약 100m 이상 변경 시에만 업데이트)
      if (_lastSentLatitude != null && _lastSentLongitude != null) {
        final latDiff = (newLatitude - _lastSentLatitude!).abs();
        final lonDiff = (newLongitude - _lastSentLongitude!).abs();

        if (latDiff < 0.001 && lonDiff < 0.001) {
          debugPrint(
            '⏭️ [Dashboard] 위치 변화 미미 (lat: ${latDiff.toStringAsFixed(6)}, lon: ${lonDiff.toStringAsFixed(6)}), 업데이트 스킵',
          );
          return;
        }
      }

      // 업데이트 시작
      _isUpdatingLocation = true;

      // 위치 정보로 사용자 업데이트
      final repo = ref.read(authRepositoryProvider);
      final updateRequest = UpdateUserRequest(
        peopleCount: 0, // 0으로 고정
        latitude: newLatitude,
        longitude: newLongitude,
        deviceToken: globalUser.deviceToken,
        reservationAlerts: globalUser.reservationAlerts,
        promotionAlerts: globalUser.promotionAlerts,
        recommendationAlerts: globalUser.recommendationAlerts,
        noticeAlerts: globalUser.noticeAlerts,
      );

      await repo.updateUser(model: updateRequest, uid: globalUser.uid);

      // 성공 시 마지막 전송 위치 업데이트
      _lastSentLatitude = newLatitude;
      _lastSentLongitude = newLongitude;

      debugPrint(
        '✅ [Dashboard] 사용자 위치 정보 업데이트 완료 (lat: ${newLatitude.toStringAsFixed(6)}, lon: ${newLongitude.toStringAsFixed(6)})',
      );
    } catch (e) {
      debugPrint('⚠️ [Dashboard] 위치 정보 업데이트 실패: $e');
      // 실패해도 무시 (백그라운드 작업)
    } finally {
      _isUpdatingLocation = false;
    }
  }

  Future<void> _onRefresh() async {
    if (!mounted) return;

    debugPrint('🔄 [REFRESH] Starting refresh...');

    try {
      final refreshNotifier = ref.read(mainDashboardRefreshProvider.notifier);
      await refreshNotifier.refresh();

      debugPrint('🎉 [REFRESH] Refresh completed successfully');
    } catch (e) {
      debugPrint('❌ [REFRESH] Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final surfaceColor = ref.watch(
      themeServiceProvider.select((theme) => theme.color.onSurface),
    );

    return Container(
      color: surfaceColor,
      child: CommonRefreshWrapper(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: const [
            HomeAppbar(),
            DashboardContentSliver(),
            DashboardNoticeSliver(),
          ],
        ),
      ),
    );
  }
}
