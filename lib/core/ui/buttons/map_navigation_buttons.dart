import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../../theme/res/palette.dart';
import '../../theme/theme_provider.dart';
import '../../services/naver/map_service.dart';
import '../../services/remote_config/remote_config_service.dart';
import '../feedback/feedback_widgets.dart';
import 'common/button.dart';
import '../../../gen/assets.gen.dart';

class MapNavigationButtons extends ConsumerWidget {
  final String placeName;
  final double latitude;
  final double longitude;
  final double? buttonHeight;
  final EdgeInsets? margin;

  const MapNavigationButtons({
    super.key,
    required this.placeName,
    required this.latitude,
    required this.longitude,
    this.buttonHeight,
    this.margin,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Container(
      margin: margin,
      child: Row(
        children: [
          Expanded(
            child: Button(
              onPressed: () => _openKakaoMap(context),
              text: '카카오맵',
              pngPath: Assets.images.auth.providers.kakao.path,
              backgroundColor: Palette.kakao,
              color: theme.color.textPrimary,
              width: double.infinity,
            ),
          ),
          SizedBox(width: theme.spacing.small),
          Expanded(
            child: Button(
              onPressed: () => _openNaverMap(context),
              text: '네이버 지도',
              pngPath: Assets.images.auth.providers.naver.path,
              backgroundColor: Palette.naver,
              color: theme.color.onPrimary,
              width: double.infinity,
            ),
          ),
          SizedBox(width: theme.spacing.small),
          // Street View 버튼
          SizedBox(
            width: 50,
            height: 55,
            child: Material(
              color: theme.color.textPrimary,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                onTap: () => _openStreetView(context),
                borderRadius: BorderRadius.circular(8),
                child: Center(
                  child: Assets.icons.actions.cam.svg(
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      theme.color.onSurface,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openNaverMap(BuildContext context) async {
    try {
      await MapService.openNaverMapNavigation(
        destinationName: placeName,
        destinationLat: latitude,
        destinationLng: longitude,
      );
      showToastMessage(context, '네이버 지도로 이동합니다');
    } catch (e) {
      showToastMessage(context, '네이버 지도를 실행할 수 없습니다');
    }
  }

  Future<void> _openKakaoMap(BuildContext context) async {
    try {
      await MapService.openKakaoMapNavigation(
        destinationName: placeName,
        destinationLat: latitude,
        destinationLng: longitude,
      );
      showToastMessage(context, '카카오맵으로 이동합니다');
    } catch (e) {
      showToastMessage(context, '카카오맵을 실행할 수 없습니다');
    }
  }

  /// Street View 가용성을 확인합니다
  Future<bool> _checkStreetViewAvailability() async {
    try {
      final apiKey = RemoteConfigService.instance.googleMapsWebKey;
      final url = 'https://maps.googleapis.com/maps/api/streetview/metadata'
          '?location=$latitude,$longitude'
          '&key=$apiKey';

      final dio = Dio();
      final response = await dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final status = data['status'] as String?;
        return status == 'OK';
      }
      return false;
    } catch (e) {
      debugPrint('Street View 가용성 확인 실패: $e');
      return false;
    }
  }

  /// Street View 화면으로 이동합니다
  Future<void> _openStreetView(BuildContext context) async {
    // 가용성 확인
    final isAvailable = await _checkStreetViewAvailability();

    if (!isAvailable) {
      if (context.mounted) {
        showToastMessage(context, '이 위치에서는 스트릿뷰를 사용할 수 없습니다');
      }
      return;
    }

    // 가용한 경우에만 화면 이동
    if (context.mounted) {
      context.pushNamed(
        'street_view',
        queryParameters: {
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'placeName': placeName,
        },
      );
    }
  }
}
