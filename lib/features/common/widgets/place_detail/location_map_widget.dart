import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../places/models/places.dart';

/// 장소 상세 정보 탭에서 사용하는 Google 지도 위젯
class LocationMapWidget extends ConsumerWidget {
  final FetchPlacesResponse place;

  const LocationMapWidget({
    super.key,
    required this.place,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final isDark = theme.brightness == Brightness.dark;

    // 위도/경도가 유효하지 않으면 표시하지 않음 (0.0은 대서양 중간 - 유효하지 않은 좌표)
    if (place.latitude == 0.0 && place.longitude == 0.0) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: theme.color.hintBackground,
          borderRadius: theme.shape.md,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_off_outlined,
                size: 48,
                color: theme.color.textSecondary,
              ),
              SizedBox(height: theme.spacing.medium),
              Text(
                '위치 정보를 사용할 수 없습니다',
                style: theme.typo.body1.copyWith(
                  color: theme.color.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final position = LatLng(place.latitude, place.longitude);

    return Container(
      height: 300,
      decoration: BoxDecoration(
        // 다크모드에서 맵 타일 로딩 중 배경색 설정
        color: isDark ? const Color(0xFF1a1a1a) : theme.color.onPrimary,
        borderRadius: theme.shape.md,
      ),
      child: ClipRRect(
        borderRadius: theme.shape.md,
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: position,
            zoom: 16,
          ),
          markers: {
            Marker(
              markerId: MarkerId(place.placeName),
              position: position,
              infoWindow: InfoWindow(
                title: place.placeName,
                snippet: place.shortAddress,
              ),
            ),
          },
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          zoomControlsEnabled: true,
          compassEnabled: true,
          mapToolbarEnabled: false,
          liteModeEnabled: false,
        ),
      ),
    );
  }
}
