import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/res/palette.dart';
import '../../theme/theme_provider.dart';
import '../../ui/buttons/common/button.dart';
import '../../ui/buttons/common/common.dart';
import '../../ui/dialogs/base_dialog.dart';
import '../../../gen/assets.gen.dart';

enum MapServiceType { naver, kakao }

class MapService {
  /// 네이버 지도 길찾기 열기
  static Future<void> openNaverMapNavigation({
    required String destinationName,
    required double destinationLat,
    required double destinationLng,
    String? startName,
    double? startLat,
    double? startLng,
  }) async {
    try {
      // 1. 먼저 장소 보기로 시도 (핀 표시)
      final placeUrl =
          'nmap://place?lat=$destinationLat&lng=$destinationLng&name=${Uri.encodeComponent(destinationName)}&appname=${Uri.encodeComponent('박물관사냥꾼')}';

      if (await canLaunchUrl(Uri.parse(placeUrl))) {
        await launchUrl(
          Uri.parse(placeUrl),
          mode: LaunchMode.externalApplication,
        );
        return;
      }

      // 2. 장소 보기가 안되면 길찾기로 시도
      final naverMapUrl = _buildNaverMapUrl(
        destinationName: destinationName,
        destinationLat: destinationLat,
        destinationLng: destinationLng,
        startName: startName,
        startLat: startLat,
        startLng: startLng,
      );

      if (await canLaunchUrl(Uri.parse(naverMapUrl))) {
        await launchUrl(
          Uri.parse(naverMapUrl),
          mode: LaunchMode.externalApplication,
        );
      } else {
        // 3. 네이버 지도 앱이 없으면 웹버전으로
        final webUrl = _buildNaverMapWebUrl(
          destinationName: destinationName,
          destinationLat: destinationLat,
          destinationLng: destinationLng,
          startName: startName,
          startLat: startLat,
          startLng: startLng,
        );

        await launchUrl(
          Uri.parse(webUrl),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      debugPrint('네이버 지도 실행 실패: $e');
      rethrow;
    }
  }

  /// 네이버 지도 앱 URL Scheme 생성
  static String _buildNaverMapUrl({
    required String destinationName,
    required double destinationLat,
    required double destinationLng,
    String? startName,
    double? startLat,
    double? startLng,
  }) {
    final Map<String, String> params = {
      'dlat': destinationLat.toString(),
      'dlng': destinationLng.toString(),
      'dname': Uri.encodeComponent(destinationName),
      'appname': Uri.encodeComponent('박물관사냥꾼'),
    };

    // 출발지가 있으면 추가
    if (startLat != null && startLng != null) {
      params['slat'] = startLat.toString();
      params['slng'] = startLng.toString();
      if (startName != null) {
        params['sname'] = Uri.encodeComponent(startName);
      }
    }

    final queryString = params.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');

    return 'nmap://route/walk?$queryString';
  }

  /// 네이버 지도 웹 URL 생성
  static String _buildNaverMapWebUrl({
    required String destinationName,
    required double destinationLat,
    required double destinationLng,
    String? startName,
    double? startLat,
    double? startLng,
  }) {
    final Map<String, String> params = {
      'ep': '$destinationLng,$destinationLat',
      'etext': Uri.encodeComponent(destinationName),
    };

    // 출발지가 있으면 추가
    if (startLat != null && startLng != null) {
      params['sp'] = '$startLng,$startLat';
      if (startName != null) {
        params['stext'] = Uri.encodeComponent(startName);
      }
    }

    final queryString = params.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');

    return 'https://map.naver.com/v5/directions?$queryString';
  }

  /// 카카오맵 장소 표시
  static Future<void> openKakaoMapNavigation({
    required String destinationName,
    required double destinationLat,
    required double destinationLng,
    String? startName,
    double? startLat,
    double? startLng,
  }) async {
    try {
      // 1. 카카오맵 앱으로 장소 표시 시도
      final placeUrl =
          'kakaomap://look?p=$destinationLat,$destinationLng&q=${Uri.encodeComponent(destinationName)}';

      if (await canLaunchUrl(Uri.parse(placeUrl))) {
        await launchUrl(
          Uri.parse(placeUrl),
          mode: LaunchMode.externalApplication,
        );
        return;
      }

      // 2. 카카오맵 앱이 없으면 웹버전으로 장소 표시
      final webUrl =
          'https://map.kakao.com/link/map/${Uri.encodeComponent(destinationName)},$destinationLat,$destinationLng';

      await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('카카오맵 실행 실패: $e');
      rethrow;
    }
  }

  /// 통합 지도 선택 다이얼로그
  static Future<void> showMapSelectionDialog({
    required BuildContext context,
    required String destinationName,
    required double destinationLat,
    required double destinationLng,
    String? startName,
    double? startLat,
    double? startLng,
  }) async {
    return showDialog(
      context: context,
      builder: (context) => const _MapSelectionDialog(),
    ).then((selectedMap) {
      if (selectedMap != null) {
        switch (selectedMap) {
          case MapServiceType.naver:
            openNaverMapNavigation(
              destinationName: destinationName,
              destinationLat: destinationLat,
              destinationLng: destinationLng,
              startName: startName,
              startLat: startLat,
              startLng: startLng,
            );
            break;
          case MapServiceType.kakao:
            openKakaoMapNavigation(
              destinationName: destinationName,
              destinationLat: destinationLat,
              destinationLng: destinationLng,
              startName: startName,
              startLat: startLat,
              startLng: startLng,
            );
            break;
        }
      }
    });
  }
}

class _MapSelectionDialog extends ConsumerWidget {
  const _MapSelectionDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return BaseDialog(
      title: '지도 앱 선택',
      content: const Text('어떤 지도 앱으로 장소를 확인하시겠습니까?'),
      actions: [
        Row(
          children: [
            Expanded(
              child: Button(
                onPressed: () => Navigator.pop(context, MapServiceType.kakao),
                text: '카카오맵',
                pngPath: Assets.images.auth.providers.kakao.path,
                backgroundColor: Palette.kakao,
                color: Colors.black,

                size: ButtonSize.small,
              ),
            ),
            SizedBox(width: theme.spacing.small),
            Expanded(
              child: Button(
                onPressed: () => Navigator.pop(context, MapServiceType.naver),
                text: '네이버 지도',
                pngPath: Assets.images.auth.providers.naver.path,
                backgroundColor: Palette.naver,
                color: Colors.white,

                size: ButtonSize.small,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

extension MapServiceExtension on MapService {
  /// 지도에서 위치만 보기
  static Future<void> showLocation({
    required String name,
    required double lat,
    required double lng,
  }) async {
    try {
      final appUrl =
          'nmap://place?lat=$lat&lng=$lng&name=${Uri.encodeComponent(name)}&appname=${Uri.encodeComponent('박물관사냥꾼')}';

      if (await canLaunchUrl(Uri.parse(appUrl))) {
        await launchUrl(
          Uri.parse(appUrl),
          mode: LaunchMode.externalApplication,
        );
      } else {
        final webUrl = 'https://map.naver.com/v5/?c=$lng,$lat,15,0,0,0,dh';
        await launchUrl(
          Uri.parse(webUrl),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      debugPrint('네이버 지도 실행 실패: $e');
      rethrow;
    }
  }
}
