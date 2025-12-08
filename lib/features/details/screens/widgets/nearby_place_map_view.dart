import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/gestures.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/utils/place_utils.dart';
import '../../../../core/constants/location_constants.dart';
import 'package:widget_to_marker/widget_to_marker.dart';
import '../../models/details.dart';
import '../../../../gen/assets.gen.dart';

/// Google Maps를 사용한 근처 장소 지도 뷰
class NearbyPlaceMapView extends ConsumerStatefulWidget {
  final double? latitude;
  final double? longitude;
  final List<FetchGoogleNearbysResponse>? nearbyPlaces;
  final int? currentPlaceType;
  final String? currentPlaceName;
  final double height;
  final bool isInteractive;

  const NearbyPlaceMapView({
    super.key,
    this.latitude,
    this.longitude,
    this.nearbyPlaces,
    this.currentPlaceType,
    this.currentPlaceName,
    this.height = 240,
    this.isInteractive = true,
  });

  @override
  ConsumerState<NearbyPlaceMapView> createState() => _NearbyPlaceMapViewState();
}

class _NearbyPlaceMapViewState extends ConsumerState<NearbyPlaceMapView> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  late CameraPosition _initialCameraPosition;

  @override
  void initState() {
    super.initState();
    // 초기 카메라 위치 설정
    _initialCameraPosition = CameraPosition(
      target: LatLng(
        widget.latitude ?? LocationConstants.defaultLocation.latitude,
        widget.longitude ?? LocationConstants.defaultLocation.longitude,
      ),
      zoom: 13.0,
    );
    _createMarkers();
  }

  @override
  void didUpdateWidget(NearbyPlaceMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude ||
        oldWidget.nearbyPlaces != widget.nearbyPlaces ||
        oldWidget.currentPlaceType != widget.currentPlaceType ||
        oldWidget.currentPlaceName != widget.currentPlaceName) {
      _createMarkers();
    }
  }

  Future<void> _createMarkers() async {
    debugPrint(
      '🗺️ 마커 생성 시작 - 중심장소 타입: ${widget.currentPlaceType}, 위치: ${widget.latitude}, ${widget.longitude}',
    );

    final List<Future<Marker?>> markerFutures = [];

    // 중심 장소 마커 생성 Future 추가
    if (widget.latitude != null && widget.longitude != null) {
      debugPrint('📍 중심 장소 마커 생성 요청 - placeType: ${widget.currentPlaceType}');
      markerFutures.add(_createCenterMarker());
    } else {
      debugPrint('⚠️ 중심 장소 위치 정보 없음');
    }

    // 근처 장소들 마커 생성 Future들 추가 (병렬 처리)
    if (widget.nearbyPlaces != null) {
      debugPrint('📌 근처 장소 마커 생성: ${widget.nearbyPlaces!.length}개');
      for (int i = 0; i < widget.nearbyPlaces!.length; i++) {
        final place = widget.nearbyPlaces![i];

        // 위치 정보가 유효한지 확인
        if (place.latitude != 0 && place.longitude != 0) {
          markerFutures.add(_createNearbyMarker(place, i));
        } else {
          debugPrint('⚠️ 근처 장소 ${i + 1} 위치 정보 없음: ${place.displayName}');
        }
      }
    } else {
      debugPrint('ℹ️ 근처 장소 데이터 없음');
    }

    // 모든 마커를 병렬로 생성
    try {
      debugPrint('⏳ ${markerFutures.length}개 마커 생성 중...');
      final markers = await Future.wait(markerFutures);
      final Set<Marker> newMarkers = {};

      int successCount = 0;
      for (final marker in markers) {
        if (marker != null) {
          newMarkers.add(marker);
          successCount++;
        }
      }

      debugPrint('✅ 마커 생성 완료: $successCount/${markers.length}개 성공');

      if (mounted) {
        setState(() {
          _markers = newMarkers;
        });
      }
    } catch (e) {
      debugPrint('❌ 마커 생성 실패: $e');
    }
  }

  /// 중심 장소 마커를 생성합니다
  Future<Marker?> _createCenterMarker() async {
    try {
      final centerIcon = await _createCustomMarker(
        widget.currentPlaceType,
        isCurrentPlace: true,
      );

      return Marker(
        markerId: const MarkerId('center_place'),
        position: LatLng(widget.latitude!, widget.longitude!),
        icon: centerIcon,
        zIndexInt: 100, // 중심 장소가 주변 장소보다 위에 표시되도록 높은 z-index 설정
        infoWindow: InfoWindow(title: widget.currentPlaceName ?? '현재 장소'),
      );
    } catch (e) {
      debugPrint('중심 장소 마커 생성 실패: $e');
      return null;
    }
  }

  /// 주변 장소 마커를 생성합니다
  Future<Marker?> _createNearbyMarker(
    FetchGoogleNearbysResponse place,
    int index,
  ) async {
    try {
      final pinIcon = await _createPinMarker();

      return Marker(
        markerId: MarkerId('nearby_$index'),
        position: LatLng(place.latitude, place.longitude),
        icon: pinIcon,
        zIndexInt: 50, // 주변 장소는 중심 장소보다 낮은 z-index 설정
        infoWindow: InfoWindow(title: place.displayName),
      );
    } catch (e) {
      debugPrint('주변 장소 마커 생성 실패: $e');
      return null;
    }
  }

  /// 흰색 배경이 있는 커스텀 마커를 생성합니다
  Future<BitmapDescriptor> _createCustomMarker(
    int? placeType, {
    bool isCurrentPlace = false,
  }) async {
    try {
      // 플레이스 타입이 유효하고 해당 자산이 존재하는 경우 직접 자산 사용
      if (placeType != null) {
        final assetPath = getPlaceTypeMiniImagePath(placeType);
        debugPrint('마커 생성 시도: $assetPath (현재 장소: $isCurrentPlace)');

        try {
          // ClusterService와 동일한 방식으로 직접 asset 로드
          final descriptor = await BitmapDescriptor.asset(
            const ImageConfiguration(size: Size(48, 48)), // 더 적절한 크기
            assetPath,
          );
          debugPrint('✅ 커스텀 마커 생성 성공: place$placeType');
          return descriptor;
        } catch (assetError) {
          debugPrint('⚠️ 자산 로드 실패 ($assetPath): $assetError - 위젯 마커로 대체');
        }
      }

      // 자산 로드 실패 시 또는 placeType이 null인 경우 위젯 마커 생성
      final AppTheme theme = ref.watch(themeServiceProvider);
      final markerWidget = Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: theme.color.onPrimary,
          shape: BoxShape.circle,
          border: Border.all(
            color: isCurrentPlace ? Colors.red : Colors.blue,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: theme.color.accentBlack.withValues(alpha: 0.25),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          isCurrentPlace ? Icons.location_on : Icons.place,
          color: isCurrentPlace ? Colors.red : Colors.blue,
          size: 28,
        ),
      );

      const logicalSize = Size(48, 48);
      final dpr = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 3.0;
      final imageSize = Size(logicalSize.width * dpr, logicalSize.height * dpr);

      final descriptor = await markerWidget.toBitmapDescriptor(
        logicalSize: logicalSize,
        imageSize: imageSize,
      );
      debugPrint('✅ 위젯 마커 생성 성공');
      return descriptor;
    } catch (e) {
      debugPrint('❌ 커스텀 마커 생성 완전 실패: $e');
      // 최종 fallback - 기본 마커
      return isCurrentPlace
          ? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed)
          : BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
    }
  }

  /// 핀 마커를 생성합니다 (작은 크기)
  Future<BitmapDescriptor> _createPinMarker() async {
    try {
      // 먼저 asset을 직접 로드 시도
      try {
        final descriptor = await BitmapDescriptor.asset(
          const ImageConfiguration(size: Size(32, 32)),
          Assets.images.places.types.pin.path,
        );
        debugPrint('✅ 핀 자산 마커 생성 성공');
        return descriptor;
      } catch (assetError) {
        debugPrint('⚠️ 핀 자산 로드 실패: $assetError - 위젯 마커로 대체');
      }

      // 자산 로드 실패 시 위젯 마커 생성
      final AppTheme theme = ref.watch(themeServiceProvider);
      final markerWidget = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
          border: Border.all(color: theme.color.onPrimary, width: 2),
          boxShadow: [
            BoxShadow(
              color: theme.color.accentBlack.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(Icons.place, color: theme.color.onPrimary, size: 20),
      );

      const logicalSize = Size(32, 32);
      final dpr = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 3.0;
      final imageSize = Size(logicalSize.width * dpr, logicalSize.height * dpr);

      final descriptor = await markerWidget.toBitmapDescriptor(
        logicalSize: logicalSize,
        imageSize: imageSize,
      );
      debugPrint('✅ 핀 위젯 마커 생성 성공');
      return descriptor;
    } catch (e) {
      debugPrint('❌ 핀 마커 생성 완전 실패: $e');
      // 최종 fallback - 기본 마커
      return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 위치 정보가 없으면 플레이스홀더 표시
    if (widget.latitude == null || widget.longitude == null) {
      return Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_off, size: 48, color: Colors.grey),
              const SizedBox(height: 8),
              Text(
                '위치 정보가 없습니다',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16.0,
                  fontFamily: 'Pretendard',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: _initialCameraPosition,
              markers: _markers,
              onMapCreated: (GoogleMapController controller) {
                _mapController = controller;
              },
              myLocationButtonEnabled: false,
              compassEnabled: false,
              mapToolbarEnabled: false,
              zoomControlsEnabled: false,
              rotateGesturesEnabled: false,
              tiltGesturesEnabled: false,
              scrollGesturesEnabled: widget.isInteractive,
              zoomGesturesEnabled: widget.isInteractive,
              gestureRecognizers: widget.isInteractive
                  ? <Factory<OneSequenceGestureRecognizer>>{
                      Factory<OneSequenceGestureRecognizer>(
                        () => EagerGestureRecognizer(),
                      ),
                    }
                  : const <Factory<OneSequenceGestureRecognizer>>{},
              // 남한 경계 제한
              cameraTargetBounds: CameraTargetBounds(
                LatLngBounds(
                  southwest: const LatLng(33.0, 124.5),
                  northeast: const LatLng(38.9, 131.9),
                ),
              ),
              minMaxZoomPreference: const MinMaxZoomPreference(5.0, 20.0),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
