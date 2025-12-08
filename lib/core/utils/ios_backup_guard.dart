import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/storage_keys.dart';

/// iOS에서 iCloud/디바이스 백업 복원 시 SharedPreferences가 복원되어
/// 온보딩/검색내역 등이 남는 문제를 완화하기 위한 가드.
///
/// - Caches 디렉터리(백업 제외)에 마커 파일을 생성해, 복원/재설치 후 첫 실행을 감지합니다.
/// - 마커가 없으면 최초 실행으로 간주하고 특정 키를 초기화합니다.
Future<void> ensureIOSFreshInstallGuard() async {
  if (!Platform.isIOS) return;
  try {
    // iOS Caches 경로 구성 (백업되지 않는 경로)
    final libraryDir = await getLibraryDirectory();
    final cachesDir = Directory('${libraryDir.path}/Caches');
    if (!await cachesDir.exists()) {
      await cachesDir.create(recursive: true);
    }

    final marker = File('${cachesDir.path}/.mh_first_run_marker');
    final exists = await marker.exists();

    if (!exists) {
      // 복원 직후 또는 신규 설치로 간주: 민감 Preferences 초기화
      final prefs = await SharedPreferences.getInstance();

      // 온보딩 플래그를 초기 상태로 되돌림 (키 제거 → 기본 true 유지)
      await prefs.remove(StorageKeys.isFirstLaunch);

      // 검색 이력 초기화
      await prefs.remove(StorageKeys.placeSearchHistory);

      // 기타 UI 일회성 표시 키가 있다면 필요 시 추가로 제거 가능
      // await prefs.remove(StorageKeys.showLibraryInfoDialog);

      // 마커 생성: 이후 실행부터는 초기화 수행하지 않음
      await marker.writeAsString('1', flush: true);
      if (kDebugMode) {
        // ignore: avoid_print
        print('[iOSFreshInstallGuard] Preferences reset on fresh run.');
      }
    }
  } catch (_) {
    // 가드는 실패해도 앱 흐름을 방해하지 않음
  }
}

