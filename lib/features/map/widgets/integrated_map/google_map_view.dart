import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/theme/theme_provider.dart';

class GoogleMapView extends ConsumerWidget {
  final Key mapKey;
  final LatLng initialTarget;
  final double initialZoom;
  final Set<Marker> markers;
  final void Function(GoogleMapController) onMapCreated;
  final void Function(CameraPosition)? onCameraMove;
  final VoidCallback? onCameraIdle;
  final void Function(LatLng)? onTap;

  const GoogleMapView({
    super.key,
    required this.mapKey,
    required this.initialTarget,
    required this.initialZoom,
    required this.markers,
    required this.onMapCreated,
    this.onCameraMove,
    this.onCameraIdle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      // 다크모드에서 맵 타일 로딩 중 배경색 설정
      color: isDark ? const Color(0xFF1a1a1a) : Colors.white,
      child: ClipRRect(
        borderRadius: BorderRadius.zero,
        child: GoogleMap(
          key: mapKey,
          initialCameraPosition: CameraPosition(
            target: initialTarget,
            zoom: initialZoom,
          ),
          mapType: MapType.normal,
          rotateGesturesEnabled: false,
          tiltGesturesEnabled: false,
          zoomGesturesEnabled: true,
          scrollGesturesEnabled: true,
          myLocationButtonEnabled: false,
          myLocationEnabled: false,
          compassEnabled: false,
          mapToolbarEnabled: false,
          indoorViewEnabled: false,
          trafficEnabled: false,
          buildingsEnabled: true,
          liteModeEnabled: false,
          minMaxZoomPreference: const MinMaxZoomPreference(6.0, 18.0),
          cameraTargetBounds: CameraTargetBounds(
            LatLngBounds(
              southwest: const LatLng(33.0, 124.5),
              northeast: const LatLng(38.9, 131.9),
            ),
          ),
          onMapCreated: onMapCreated,
          onCameraMove: onCameraMove,
          onCameraIdle: onCameraIdle,
          onTap: onTap,
          markers: markers,
        ),
      ),
    );
  }
}
