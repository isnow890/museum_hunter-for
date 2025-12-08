import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:widget_to_marker/widget_to_marker.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../../core/constants/location_constants.dart';
import '../../../gen/assets.gen.dart';
import '../../visited/providers/visited_notifier_provider.dart';
import '../../finder/providers/selected_region_notifier_provider.dart';
import '../../finder/screens/widgets/place_list_bottom_sheet.dart';
import '../../places/models/places.dart';
import '../../places/providers/place_providers.dart';
import '../../finder/providers/visible_places_provider.dart';
import '../services/marker_manager_service.dart';
import '../services/map_state_service.dart';
import 'dart:async';
import '../../finder/providers/bottom_sheet_provider.dart';
import '../../finder/providers/selected_place_provider.dart';
import '../../finder/screens/widgets/place_type_filter_overlay.dart';
import 'integrated_map/google_map_view.dart';
import 'integrated_map/visited_legend.dart';
import 'integrated_map/map_controls_panel.dart';
import '../../finder/providers/library_toggle_provider.dart';
import '../../finder/models/region_state.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';

/// 지도와 장소 목록이 통합된 화면 위젯
/// 네이버 지도를 사용하여 장소를 표시하고, 하단에 장소 목록 시트를 제공합니다.
class IntegratedMap extends ConsumerStatefulWidget {
  /// 검색 모드 여부
  final bool isSearchMode;

  const IntegratedMap({required this.isSearchMode, super.key});

  @override
  ConsumerState<IntegratedMap> createState() => _IntegratedMapState();
}

class _IntegratedMapState extends ConsumerState<IntegratedMap> {
  // 로깅 제어: 필요 시 상세 로그 출력
  static const bool _verbose = false;
  void _log(String message) {
    if (kDebugMode && _verbose) debugPrint('[IntegratedMap] ' + message);
  }

  // 상수들 - 성능 최적화를 위한 debounce 지연
  static const Duration _debounceDelay = Duration(milliseconds: 50);

  // 카메라 위치 변화 감지를 위한 임계값
  static const double _minMoveThreshold = 0.0001; // 약 10m 이하 변화는 무시

  // 지도 컨트롤러
  late GoogleMapController _mapController;

  // 서비스 및 컨트롤러
  late MarkerManagerService _markerManager;
  late MapStateService _mapStateService;

  // Google Maps 마커 세트
  Set<Marker> _markers = {};

  // 제스처 처리 변수들
  Timer? _debounceTimer;
  Timer? _markerUpdateDebounceTimer; // 마커 업데이트 디바운스용
  bool _isDraggingMap = false;

  // 이전 카메라 위치 추적 (변화량 체크용)
  LatLng? _lastCameraPosition;

  // iOS 중복 마커 방지용 락
  bool _isUpdatingLocationMarker = false;

  // 마커 로딩 상태
  bool _isMarkersLoading = false;

  // Google Map 키 (성능 최적화)
  final Key _mapKey = const ValueKey('google_map');

  // BitmapDescriptor 캐시 (성능 최적화)
  BitmapDescriptor? _cachedLocationMarkerIcon;

  // 화면 크기 캐시 (타이머 콜백에서 안전한 접근)
  Size? _screenSize;

  @override
  void initState() {
    super.initState();

    // 서비스 및 컨트롤러 초기화
    _markerManager = MarkerManagerService(ref: ref, context: context);
    _mapStateService = MapStateService(ref: ref);

    // 초기 로딩 지연을 줄이기 위한 에셋 프리캐시
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = context;
      if (!mounted) return;
      // 기본 장소 타입 아이콘 (1~7) + visited + 현재위치 아이콘
      const basePlaceTypes = [1, 2, 3, 4, 5, 6, 7];
      for (final t in basePlaceTypes) {
        precacheImage(
          AssetImage('assets/images/places/mini/place${t}_mini.png'),
          ctx,
        );
      }
      precacheImage(
        AssetImage(Assets.images.places.mini.visitedMini.path),
        ctx,
      );
      precacheImage(AssetImage(Assets.images.states.smile.path), ctx);
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _markerUpdateDebounceTimer?.cancel();
    _markerManager.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onGlobalPlacesChanged(
    AsyncValue<List<FetchPlacesResponse>>? previous,
    AsyncValue<List<FetchPlacesResponse>> current,
  ) {
    if (current.hasValue && _mapStateService.isMapReady) {
      final shouldUpdate =
          previous?.hasValue != true ||
          !_markerManager.isInitialMarkerUpdateDone;
      if (shouldUpdate) {
        _log('장소 데이터 로드됨 - 가시 영역 및 마커 업데이트');
        _updateVisibleRegion();
        _updateMarkers();
      }
    }
  }

  void _onVisitedStateChanged(
    Map<int, bool>? previous,
    Map<int, bool> current,
  ) {
    if (previous == null ||
        identical(previous, current) ||
        !_mapStateService.isMapReady) {
      return;
    }

    _log('방문 상태 변경 감지 - 마커 캐시 무효화 및 업데이트');
    for (final placeNo in current.keys) {
      final previousVisited = previous[placeNo] ?? false;
      final currentVisited = current[placeNo] ?? false;

      if (previousVisited != currentVisited) {
        _log('장소 $placeNo의 방문 상태가 $previousVisited → $currentVisited로 변경됨');
        _markerManager.handleVisitedStateChange(placeNo);
      }
    }

    _updateMarkers();
  }

  void _onSelectedRegionChanged(RegionState? previous, RegionState? current) {
    if (current != null &&
        current.latitude != null &&
        current.longitude != null &&
        _mapStateService.isMapReady) {
      final targetPosition = LatLng(current.latitude!, current.longitude!);

      // 비동기 작업을 Future.microtask로 분리
      Future.microtask(
        () => _animateToPosition(
          targetPosition,
          LocationConstants.defaultZoom,
          '선택된 지역(${current.selectedRegionName} ${current.selectedDistrictName})으로 '
          '카메라 이동: 위도=${current.latitude}, 경도=${current.longitude}, 줌=${LocationConstants.defaultZoom}',
        ),
      );
    }
  }

  void _onSelectedPlaceChanged(
    SelectedPlaceState? previous,
    SelectedPlaceState current,
  ) {
    if (current.selectedPlace != null && _mapStateService.isMapReady) {
      final place = current.selectedPlace!;
      final targetPosition = LatLng(place.latitude, place.longitude);

      // 비동기 작업을 Future.microtask로 분리
      Future.microtask(
        () => _animateToPosition(
          targetPosition,
          LocationConstants.detailZoom,
          '선택된 장소(${place.placeName})으로 카메라 이동: '
          '위도=${place.latitude}, 경도=${place.longitude}, 줌=${LocationConstants.detailZoom}',
        ),
      );
    }
  }

  void _onVisiblePlacesChanged(
    VisiblePlacesState? previous,
    VisiblePlacesState current,
  ) {
    if (_mapStateService.isMapReady) {
      _log('가시 영역 장소 변경됨 - 마커 업데이트');
      _updateMarkers();
    }
  }

  void _onLibraryToggleChanged(bool? previous, bool current) {
    if (_mapStateService.isMapReady) {
      _log('도서관 토글 상태 변경됨 - 마커 업데이트');
      _updateMarkers();
    }
  }

  @override
  void didUpdateWidget(covariant IntegratedMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    _mapStateService.onWidgetUpdate(
      isSearchModeChanged: oldWidget.isSearchMode != widget.isSearchMode,
      onUpdateAllMarkers: _updateMarkers,
    );
  }

  /// 지도에 표시되는 마커를 업데이트합니다. - iOS 중복 마커 방지 개선
  Future<void> _updateMarkers() async {
    // 디바운스: 빠른 연속 호출 시 타이머 리셋
    _markerUpdateDebounceTimer?.cancel();
    _markerUpdateDebounceTimer = Timer(
      const Duration(milliseconds: 50),
      () async {
        await _performMarkerUpdate();
      },
    );
  }

  /// 실제 마커 업데이트 수행
  Future<void> _performMarkerUpdate() async {
    if (mounted) {
      setState(() {
        _isMarkersLoading = true;
      });
    }

    try {
      final newMarkers = await _markerManager.getMarkersForGoogleMap(
        mapController: _mapController,
        isMapReady: _mapStateService.isMapReady,
        isMounted: mounted,
        onRetryUpdate: _performMarkerUpdate,
      );

      if (mounted && newMarkers != null) {
        final markersWithLocation = Set<Marker>.from(newMarkers);
        final locationMarker = await _buildCurrentLocationMarkerFromState();
        if (locationMarker != null) {
          markersWithLocation.add(locationMarker);
        }

        setState(() {
          // iOS에서 중복 마커 방지를 위해 기존 마커 완전히 제거 후 새 마커 설정
          _markers.clear();
          _markers = markersWithLocation;
          _isMarkersLoading = false;
        });

        // iOS에서 마커 업데이트 후 추가 안정화
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          await Future.delayed(const Duration(milliseconds: 30));

          // iOS에서 중복 마커 추가 체크 및 정리
          if (mounted) {
            _cleanupDuplicateMarkersForIOS();
          }
        }
      } else if (mounted) {
        setState(() {
          _isMarkersLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isMarkersLoading = false;
        });
      }
      _log('마커 업데이트 실패: $e');
    }
  }

  /// 카메라를 지정된 위치로 이동합니다.
  Future<void> _animateToPosition(
    LatLng position,
    double zoom,
    String logMessage,
  ) async {
    final cameraPosition = CameraPosition(target: position, zoom: zoom);

    await _mapController.animateCamera(
      CameraUpdate.newCameraPosition(cameraPosition),
    );

    _log(logMessage);
  }

  /// 현재 위치를 새로 가져와서 내 위치 마커만 업데이트합니다.
  Future<void> _moveToCurrentLocation() async {
    try {
      _log('moveToCurrentLocation: 최신 위치로 마커 업데이트 요청');

      // 현재 위치 버튼 전용 새 위치 가져오기 (전체 상태 갱신 없이)
      final newPosition = await _getCurrentLocationDirectly();

      if (newPosition != null) {
        _log(
          'moveToCurrentLocation: lat=${newPosition.latitude}, lng=${newPosition.longitude}',
        );

        // 내 위치 마커만 업데이트 (다른 마커들은 그대로 유지)
        await _updateCurrentLocationMarkerOnly(newPosition);

        // 카메라를 새 위치로 이동
        await _animateToPosition(
          newPosition,
          LocationConstants.detailZoom,
          '✅ [현재위치] 마커 업데이트 및 카메라 이동 완료',
        );
      } else {
        _log('moveToCurrentLocation: 위치 정보를 가져올 수 없음');
      }
    } catch (e) {
      _log('moveToCurrentLocation 실패: $e');
    }
  }

  /// 직접 위치를 가져옵니다 (provider 갱신 없이)
  Future<LatLng?> _getCurrentLocationDirectly() async {
    try {
      // 위치 정보 새로고침
      final notifier = ref.read(myLocationNotifierProvider.notifier);
      await notifier.refreshLocation();

      // 새로고침된 위치 정보 가져오기
      final locationState = ref.read(myLocationNotifierProvider);
      if (locationState.hasValue && locationState.value != null) {
        final position = locationState.value!.position;
        return LatLng(position.latitude, position.longitude);
      }
      return null;
    } catch (e) {
      _log('직접 위치 가져오기 실패: $e');
      return null;
    }
  }

  /// 내 위치 마커만 업데이트합니다 (다른 마커들은 유지) - iOS 중복 마커 방지 개선
  Future<void> _updateCurrentLocationMarkerOnly(LatLng newPosition) async {
    // iOS 중복 마커 방지 - 이미 업데이트 중이면 무시
    if (_isUpdatingLocationMarker) {
      _log('updateCurrentLocationMarkerOnly: 이미 업데이트 중, 스킵');
      return;
    }

    _isUpdatingLocationMarker = true;

    try {
      // iOS에서 더 안전한 마커 제거를 위해 명시적으로 필터링
      final existingMarkers = <Marker>{};

      // 내 위치 마커가 아닌 것들만 복사 (iOS에서 더 안전)
      for (final marker in _markers) {
        if (marker.markerId.value != 'current_location') {
          existingMarkers.add(marker);
        }
      }

      _log(
        'updateCurrentLocationMarkerOnly: 기존 ${_markers.length} → 유지 ${existingMarkers.length}',
      );

      // 새 위치로 내 위치 마커 생성
      final newLocationMarker = await _createCurrentLocationMarker(newPosition);

      if (newLocationMarker != null) {
        existingMarkers.add(newLocationMarker);

        if (mounted) {
          setState(() {
            // iOS에서 마커 중복 방지를 위해 완전히 새로운 Set으로 교체
            _markers = Set<Marker>.from(existingMarkers);
          });

          // iOS에서 추가 안정화를 위한 약간의 지연
          if (defaultTargetPlatform == TargetPlatform.iOS) {
            await Future.delayed(const Duration(milliseconds: 50));
          }
        }

        _log('updateCurrentLocationMarkerOnly: 완료, 총 ${_markers.length}개');
      }
    } catch (e) {
      _log('updateCurrentLocationMarkerOnly 실패: $e');
    } finally {
      _isUpdatingLocationMarker = false;
    }
  }

  /// iOS에서 중복 마커를 정리합니다 (특히 내위치 마커 중복 방지)
  void _cleanupDuplicateMarkersForIOS() {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;

    try {
      final markersByType = <String, List<Marker>>{};

      // 마커 타입별로 그룹화
      for (final marker in _markers) {
        final markerId = marker.markerId.value;
        if (!markersByType.containsKey(markerId)) {
          markersByType[markerId] = [];
        }
        markersByType[markerId]!.add(marker);
      }

      // 중복된 마커가 있는지 확인
      bool hasDuplicates = false;
      for (final entry in markersByType.entries) {
        if (entry.value.length > 1) {
          _log('[iOS중복정리] ${entry.key} 마커가 ${entry.value.length}개 중복됨');
          hasDuplicates = true;
        }
      }

      // 중복이 있으면 정리
      if (hasDuplicates) {
        final cleanMarkers = <Marker>{};
        for (final entry in markersByType.entries) {
          // 각 타입별로 가장 최근 마커만 유지
          if (entry.value.isNotEmpty) {
            cleanMarkers.add(entry.value.last);
          }
        }

        if (mounted && cleanMarkers.length != _markers.length) {
          setState(() {
            _markers = cleanMarkers;
          });
          _log('iOS duplicate cleanup: ${cleanMarkers.length}개로 정리');
        }
      }
    } catch (e) {
      _log('iOS duplicate cleanup 실패: $e');
    }
  }

  /// 특정 위치에 내 위치 마커를 생성합니다
  Future<Marker?> _createCurrentLocationMarker(LatLng position) async {
    try {
      // 캐시된 아이콘이 없으면 생성
      if (_cachedLocationMarkerIcon == null) {
        // 마커 위젯 생성
        final markerWidget = Container(
          width: 50, // 80% 축소
          height: 50,
          decoration: BoxDecoration(
            // Keep current-location marker background solid black regardless of theme
            color: Colors.black,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Assets.images.states.smile.image(
              width: 40,
              height: 40,
              fit: BoxFit.contain,
            ),
          ),
        );

        final dpr = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 3.0;
        _cachedLocationMarkerIcon = await markerWidget.toBitmapDescriptor(
          logicalSize: const Size(50, 50),
          imageSize: Size(50 * dpr, 50 * dpr),
        );
      }

      return Marker(
        markerId: const MarkerId('current_location'),
        position: position,
        icon: _cachedLocationMarkerIcon!,
        infoWindow: const InfoWindow(title: '현재 위치', snippet: '내 위치'),
        consumeTapEvents: true,
        zIndexInt: 1000,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ [현재위치] 마커 생성 실패: $e');
      }
      return null;
    }
  }

  Future<Marker?> _buildCurrentLocationMarkerFromState() async {
    final locationState = ref.read(myLocationNotifierProvider);
    if (!locationState.hasValue || locationState.value == null) {
      return null;
    }

    final position = locationState.value!.position;
    return _createCurrentLocationMarker(
      LatLng(position.latitude, position.longitude),
    );
  }

  /// 지도가 생성될 때 호출되는 콜백 함수입니다.
  void _onMapCreated(GoogleMapController controller) async {
    setState(() {
      _mapController = controller;
    });

    // iOS에서 지도 렌더링 안정화를 위한 강제 리페인트
    try {
      if (mounted) {
        // 서비스들에 지도 컨트롤러 설정
        _mapStateService.onMapControllerReady(controller);

        // iOS에서 초기 렌더링 문제 해결을 위한 가벼운 줌 조정
        await controller.animateCamera(
          CameraUpdate.zoomBy(0.001), // 거의 감지되지 않는 줌 변경으로 렌더링 트리거
        );

        // 지도 초기화 완료 후 마커 및 가시 영역 업데이트
        _mapStateService.onMapInitializationComplete(
          isMounted: mounted,
          onUpdateMarkers: _updateMarkers,
          onUpdateVisibleRegion: _updateVisibleRegion,
        );
      }
    } catch (e) {
      _log('onMapCreated 초기화 오류: $e');
    }
  }

  /// 카메라가 이동할 때 호출되는 콜백 함수입니다.
  void _onCameraMove(CameraPosition position) {
    // 드래그 시작을 감지하고 바텀시트 최소화
    if (!_isDraggingMap) {
      _log('지도 드래그 시작 감지: 바텀시트 최소화');
      ref.read(bottomSheetProvider.notifier).minimize();
      _isDraggingMap = true;
    }
  }

  /// 카메라 이동이 완료되었을 때 호출되는 콜백 함수입니다. (Debounce 적용)
  void _onCameraIdle() async {
    _log('카메라 이동 완료');
    _isDraggingMap = false;

    // 카메라 이동 완료 후 가시 영역 및 마커 업데이트
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDelay, () async {
      // 화면 크기가 캐시되지 않았으면 현재 context에서 가져오기
      if (_screenSize == null && mounted) {
        _screenSize = MediaQuery.of(context).size;
      }

      // 현재 카메라 위치 가져오기 (캐시된 화면 크기 사용)
      final screenSize = _screenSize ?? const Size(400, 800); // 폴백 크기

      try {
        final currentPosition = await _mapController.getLatLng(
          ScreenCoordinate(
            x: (screenSize.width / 2).round(),
            y: (screenSize.height / 2).round(),
          ),
        );

        // 이전 위치와 비교하여 변화량 체크
        if (_lastCameraPosition != null) {
          final latDiff =
              (currentPosition.latitude - _lastCameraPosition!.latitude).abs();
          final lngDiff =
              (currentPosition.longitude - _lastCameraPosition!.longitude)
                  .abs();

          // 변화가 임계값보다 작으면 업데이트 건너뛰기
          if (latDiff < _minMoveThreshold && lngDiff < _minMoveThreshold) {
            _log('카메라 위치 변화가 작음 (lat: $latDiff, lng: $lngDiff) → 업데이트 건너뛰기');
            return;
          }
        }

        // 위치가 충분히 변경된 경우에만 업데이트
        _log('카메라 이동 완료 → 가시 영역/마커 업데이트');
        _lastCameraPosition = currentPosition;
        _updateVisibleRegion();
        _updateMarkers();
      } catch (e) {
        _log('카메라 위치 가져오기 실패 (무시됨): $e');
      }
    });
  }

  /// 지도에 표시되는 영역을 업데이트합니다.
  Future<void> _updateVisibleRegion() async {
    _log('_updateVisibleRegion 호출');
    await _mapStateService.updateVisibleRegion(_mapController);
    _log('_updateVisibleRegion 완료');
  }

  /// 지도 배경 탭 시 호출되는 콜백
  void _onMapTap(LatLng position) {
    _log('지도 배경 탭 → 바텀시트 최소화');
    ref.read(bottomSheetProvider.notifier).minimize();
  }

  @override
  Widget build(BuildContext context) {
    final locationResult = ref.watch(myLocationNotifierProvider);

    // 화면 크기 캐싱 (타이머 콜백에서 안전한 접근)
    _screenSize = MediaQuery.of(context).size;

    // Provider 리스너 등록 - build 메서드 내에서 등록하여 자동 해제
    ref.listen(globalPlacesNotifierProvider, _onGlobalPlacesChanged);
    ref.listen<Map<int, bool>>(visitedStateProvider, _onVisitedStateChanged);
    ref.listen<RegionState?>(selectedRegionProvider, _onSelectedRegionChanged);
    ref.listen<SelectedPlaceState>(
      selectedPlaceProvider,
      _onSelectedPlaceChanged,
    );
    ref.listen<VisiblePlacesState>(
      visiblePlacesProvider,
      _onVisiblePlacesChanged,
    );
    ref.listen<bool>(libraryToggleProvider, _onLibraryToggleChanged);

    return Stack(
      children: [
        _buildGoogleMapView(locationResult),
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: PlaceTypeFilterOverlay(),
        ),
        const Positioned(top: 60, right: 8, child: VisitedLegend()),
        MapControlsPanel(
          onCurrentLocation: _moveToCurrentLocation,
          isLoading: locationResult.isLoading,
        ),
        if (_isMarkersLoading) _buildMarkerLoadingIndicator(),
        const PlaceListBottomSheet(),
      ],
    );
  }

  Widget _buildGoogleMapView(AsyncValue<dynamic> locationResult) {
    return GoogleMapView(
      mapKey: _mapKey,
      initialTarget: LatLng(
        locationResult.value?.position.latitude ??
            LocationConstants.defaultLocation.latitude,
        locationResult.value?.position.longitude ??
            LocationConstants.defaultLocation.longitude,
      ),
      initialZoom: LocationConstants.defaultZoom,
      markers: _markers,
      onMapCreated: _onMapCreated,
      onCameraMove: _onCameraMove,
      onCameraIdle: _onCameraIdle,
      onTap: _onMapTap,
    );
  }

  Widget _buildMarkerLoadingIndicator() {
    return Positioned(
      bottom: 100,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          key: ValueKey('marker_loading_$hashCode'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLoadingIndicator(
                type: AppLoadingType.minimal,
                size: 16,
                strokeWidth: 2,
                color: Colors.white,
                center: false,
              ),
              SizedBox(width: 8),
              Text(
                '로딩중',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
