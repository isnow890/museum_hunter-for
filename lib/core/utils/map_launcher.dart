import 'dart:io' show Platform;

import 'package:url_launcher/url_launcher.dart';

Future<bool> openNaverMap({
  required double latitude,
  required double longitude,
  String? placeName,
}) async {
  final encodedName =
      placeName != null ? Uri.encodeComponent(placeName) : '목적지';
  final appUri = Uri.parse(
    'nmap://place?lat=$latitude&lng=$longitude&name=$encodedName',
  );

  if (await canLaunchUrl(appUri)) {
    return launchUrl(appUri);
  }

  final fallbackUri = Uri.parse(
    'https://map.naver.com/v5/search/$encodedName?c=$longitude,$latitude,15,0,0,0,dh',
  );

  return launchUrl(
    fallbackUri,
    mode: LaunchMode.externalApplication,
  );
}

Future<bool> openKakaoMap({
  required double latitude,
  required double longitude,
  String? placeName,
}) async {
  final encodedName =
      placeName != null ? Uri.encodeComponent(placeName) : '목적지';
  final appUri = Uri.parse('kakaomap://look?p=$latitude,$longitude');

  if (await canLaunchUrl(appUri)) {
    return launchUrl(appUri);
  }

  final fallbackName =
      Platform.isIOS ? encodedName : encodedName.replaceAll('+', '%20');
  final fallbackUri = Uri.parse(
    'https://map.kakao.com/link/map/$fallbackName,$latitude,$longitude',
  );

  return launchUrl(
    fallbackUri,
    mode: LaunchMode.externalApplication,
  );
}
