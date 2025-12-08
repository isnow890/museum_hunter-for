import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../remote_config/remote_config_service.dart';
import '../../ui/dialogs/custom_yes_no_dialog.dart';
import '../../storage/storage_keys.dart';

class AppUpdateService {
  static AppUpdateService? _instance;
  static AppUpdateService get instance => _instance ??= AppUpdateService._();

  AppUpdateService._();

  /// 특정 버전의 업데이트를 "나중에" 선택했는지 확인
  Future<bool> _isVersionSkipped(String version) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('${StorageKeys.skipUpdateVersionPrefix}$version') ?? false;
    } catch (e) {
      debugPrint('❌ [AppUpdateService] 건너뛴 버전 확인 오류: $e');
      return false;
    }
  }

  /// 특정 버전의 업데이트를 "나중에" 선택으로 저장
  Future<void> _skipVersion(String version) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('${StorageKeys.skipUpdateVersionPrefix}$version', true);
      debugPrint('🔄 [AppUpdateService] 버전 $version "나중에" 선택 저장됨');
    } catch (e) {
      debugPrint('❌ [AppUpdateService] 건너뛴 버전 저장 오류: $e');
    }
  }

  /// 건너뛴 버전 정보 초기화 (새로운 버전이 나왔을 때)
  Future<void> _clearOldSkippedVersions(String currentLatestVersion) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where(
        (key) => key.startsWith(StorageKeys.skipUpdateVersionPrefix),
      );

      for (final key in keys) {
        final version = key.replaceFirst(StorageKeys.skipUpdateVersionPrefix, '');
        // 현재 최신 버전보다 낮은 버전들의 skip 정보는 삭제
        if (_compareVersions(version, currentLatestVersion) < 0) {
          await prefs.remove(key);
          debugPrint('🔄 [AppUpdateService] 이전 버전 $version skip 정보 삭제');
        }
      }
    } catch (e) {
      debugPrint('❌ [AppUpdateService] 이전 건너뛴 버전 정리 오류: $e');
    }
  }

  /// 버전 비교 함수
  int _compareVersions(String version1, String version2) {
    try {
      List<int> v1Parts = version1.split('.').map(int.parse).toList();
      List<int> v2Parts = version2.split('.').map(int.parse).toList();

      // 길이를 맞춤 (1.0 vs 1.0.0)
      while (v1Parts.length < v2Parts.length) v1Parts.add(0);
      while (v2Parts.length < v1Parts.length) v2Parts.add(0);

      for (int i = 0; i < v1Parts.length; i++) {
        if (v1Parts[i] < v2Parts[i]) return -1;
        if (v1Parts[i] > v2Parts[i]) return 1;
      }
      return 0;
    } catch (e) {
      debugPrint('버전 비교 오류: $e (version1: $version1, version2: $version2)');
      // 버전 파싱에 실패하면 업데이트 불필요로 처리
      return 0;
    }
  }

  /// 현재 앱 버전 가져오기
  Future<String> _getCurrentVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  /// 업데이트 필요 여부 체크
  Future<UpdateInfo> checkForUpdate() async {
    try {
      final currentVersion = await _getCurrentVersion();
      final remoteConfig = RemoteConfigService.instance;

      final minVersion = remoteConfig.minVersion;
      final latestVersion = remoteConfig.latestVersion;
      final forceUpdate = remoteConfig.forceUpdate;
      final releaseNotes = remoteConfig.updateReleaseNotes;

      // 이전 버전의 skip 정보 정리
      await _clearOldSkippedVersions(latestVersion);

      // 현재 버전이 최소 버전보다 낮으면 강제 업데이트 (skip 무시)
      if (_compareVersions(currentVersion, minVersion) < 0) {
        return UpdateInfo(
          isUpdateRequired: true,
          isForceUpdate: true,
          currentVersion: currentVersion,
          latestVersion: latestVersion,
          releaseNotes: releaseNotes,
        );
      }

      // 현재 버전이 최신 버전보다 낮으면 선택적 업데이트 체크
      if (_compareVersions(currentVersion, latestVersion) < 0) {
        // 해당 버전을 "나중에" 선택했는지 확인
        final isSkipped = await _isVersionSkipped(latestVersion);

        if (isSkipped && !forceUpdate) {
          // 건너뛴 버전이고 강제가 아니면 업데이트 불필요
          debugPrint('🔄 [AppUpdateService] 버전 $latestVersion는 "나중에" 선택되어 건너뜀');
          return UpdateInfo(
            isUpdateRequired: false,
            isForceUpdate: false,
            currentVersion: currentVersion,
            latestVersion: latestVersion,
            releaseNotes: releaseNotes,
          );
        }

        return UpdateInfo(
          isUpdateRequired: true,
          isForceUpdate: forceUpdate,
          currentVersion: currentVersion,
          latestVersion: latestVersion,
          releaseNotes: releaseNotes,
        );
      }

      // 업데이트 불필요
      return UpdateInfo(
        isUpdateRequired: false,
        isForceUpdate: false,
        currentVersion: currentVersion,
        latestVersion: latestVersion,
        releaseNotes: releaseNotes,
      );
    } catch (e) {
      debugPrint('업데이트 체크 실패: $e');
      return const UpdateInfo(
        isUpdateRequired: false,
        isForceUpdate: false,
        currentVersion: 'Unknown',
        latestVersion: 'Unknown',
        releaseNotes: '',
      );
    }
  }

  /// 스토어로 이동 (강제 업데이트 시 앱 종료)
  Future<void> _launchStore({bool isForceUpdate = false}) async {
    final remoteConfig = RemoteConfigService.instance;
    final storeUrl = Platform.isAndroid
        ? remoteConfig.androidStoreUrl
        : remoteConfig.iosStoreUrl;

    final uri = Uri.parse(storeUrl);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);

        // 강제 업데이트인 경우에만 앱 종료
        if (isForceUpdate) {
          debugPrint('🔄 [AppUpdateService] 강제 업데이트 - 스토어 이동 후 앱 종료');
          _exitApp();
        } else {
          debugPrint('🔄 [AppUpdateService] 선택적 업데이트 - 스토어 이동 (앱 유지)');
        }
      } else {
        debugPrint('❌ [AppUpdateService] 스토어 URL 실행 실패: $storeUrl');
      }
    } catch (e) {
      debugPrint('❌ [AppUpdateService] 스토어 실행 오류: $e');
    }
  }

  /// 앱 종료
  void _exitApp() {
    try {
      if (Platform.isIOS) {
        // iOS에서는 exit(0) 사용
        exit(0);
      } else {
        // Android에서는 SystemNavigator.pop() 사용
        SystemNavigator.pop();
      }
    } catch (e) {
      debugPrint('❌ [AppUpdateService] 앱 종료 오류: $e');
      // 안드로이드 대체 방법
      SystemNavigator.pop();
    }
  }

  /// 업데이트 다이얼로그 표시
  Future<void> showUpdateDialog(
    BuildContext context,
    UpdateInfo updateInfo,
  ) async {
    if (!updateInfo.isUpdateRequired) return;

    // 다이얼로그 내용 구성
    final content = _buildUpdateContent(updateInfo);

    if (updateInfo.isForceUpdate) {
      // 강제 업데이트: "업데이트" 버튼만 표시
      await showCustomYesNoDialog(
        context: context,
        title: '필수 업데이트',
        content: content,
        yesTitle: '업데이트',
        showNoButton: false,
        onYes: () async {
          await _launchStore(isForceUpdate: true);
          exit(0);
        },
      );
    } else {
      // 선택적 업데이트: "나중에" + "업데이트" 버튼
      final result = await showCustomYesNoDialog(
        context: context,
        title: '새 버전이 있습니다',
        content: content,
        yesTitle: '업데이트',
        noTitle: '나중에',
        showNoButton: true,
      );

      if (result == true) {
        // 업데이트 선택
        await _launchStore(isForceUpdate: false);
        exit(0);
      } else if (result == false) {
        // 나중에 선택
        await _skipVersion(updateInfo.latestVersion);
      }
    }
  }

  /// 업데이트 다이얼로그 내용 생성
  String _buildUpdateContent(UpdateInfo updateInfo) {
    final buffer = StringBuffer();

    // 기본 메시지
    if (updateInfo.isForceUpdate) {
      buffer.writeln('앱을 계속 사용하려면 업데이트가 필요합니다.');
    } else {
      buffer.writeln('더 나은 기능과 성능 개선이 포함되어 있습니다.');
    }

    // 릴리스 노트
    if (updateInfo.releaseNotes.isNotEmpty) {
      buffer.writeln('\n업데이트 내용:');
      buffer.writeln(updateInfo.releaseNotes);
    }

    // 버전 정보
    buffer.writeln('\n현재 버전: ${updateInfo.currentVersion}');
    buffer.writeln('최신 버전: ${updateInfo.latestVersion}');

    return buffer.toString();
  }

  /// 앱 시작시 업데이트 체크 및 다이얼로그 표시
  Future<void> checkAndShowUpdateDialog(BuildContext context) async {
    final updateInfo = await checkForUpdate();
    if (updateInfo.isUpdateRequired && context.mounted) {
      await showUpdateDialog(context, updateInfo);
    }
  }
}

/// 업데이트 정보 모델
class UpdateInfo {
  final bool isUpdateRequired;
  final bool isForceUpdate;
  final String currentVersion;
  final String latestVersion;
  final String releaseNotes;

  const UpdateInfo({
    required this.isUpdateRequired,
    required this.isForceUpdate,
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseNotes,
  });

  @override
  String toString() {
    return 'UpdateInfo(isUpdateRequired: $isUpdateRequired, isForceUpdate: $isForceUpdate, currentVersion: $currentVersion, latestVersion: $latestVersion)';
  }
}
