import 'dart:convert';
import 'dart:io';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../storage/storage_keys.dart';

/// Firebase Remote Config를 사용하여 원격 구성 값을 관리하는 서비스 클래스입니다.
///
/// 이 서비스는 싱글턴 패턴으로 구현되어 앱 전역에서 단일 인스턴스를 통해
/// API 키, 기능 플래그, URL 등 다양한 설정 값을 원격으로 제어할 수 있도록 합니다.
class RemoteConfigService {
  // 싱글턴 인스턴스
  static RemoteConfigService? _instance;
  static RemoteConfigService get instance =>
      _instance ??= RemoteConfigService._();

  // private 생성자
  RemoteConfigService._();

  // Firebase Remote Config 인스턴스
  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;

  // Remote Config에서 사용하는 키들을 상수로 정의합니다.
  // 이렇게 하면 오타를 방지하고 코드의 가독성을 높일 수 있습니다.
  static const String _apiUrlKey = 'api_url';
  static const String _naverMapApiKey = 'naver_map_api_key';
  static const String _naverClientIdKey = 'naver_client_id';
  static const String _naverClientSecretKey = 'naver_client_secret';
  static const String _isAdVisibleKey = 'is_ad_visible';
  static const String _kakaoNativeAppKey = 'kakao_native_app_key';
  static const String _termsUrlKey = 'terms_url';
  static const String _privacyUrlKey = 'privacy_url';
  static const String _testIdKey = 'test_id';
  static const String _testPasswordKey = 'test_password';
  static const String _reportWrongPlaceInformationUrlKey =
      'report_wrong_place_information_url';
  static const String _requestAddNewPlaceUrlKey = 'request_add_new_place_url';
  static const String _admobAppIdIosKey = 'admob_app_id_ios';
  static const String _apiKey = 'api_key';
  static const String _geminiApiKey = 'gemini_api_key';
  static const String _googleMapsWebKey = 'google_maps_web_key';
  static const String _aladinUsedOnlineUrlKey = 'aladin_used_online_url';
  static const String _aladinUsedStoreUrlKey = 'aladin_used_store_url';
  static const String _yes24UsedOnlineUrlKey = 'yes24_used_online_url';
  static const String _yes24UsedStoreUrlKey = 'yes24_used_store_url';
  // 광고 단위 ID는 RC 키 패턴으로 관리: ad_unit_<placement>_<platform>

  // 앱 업데이트(Upgrader) 관련 키들 - 단순 버전 관리
  static const String _minVersionKey = 'min_version';
  static const String _latestVersionKey = 'latest_version';
  static const String _forceUpdateKey = 'force_update';
  static const String _updateReleaseNotesKey = 'update_release_notes';
  static const String _androidStoreUrlKey = 'android_store_url';
  static const String _iosStoreUrlKey = 'ios_store_url';
  static const String _maintenanceMessageKey = 'maintenance_message';

  // Remote Config에서 값을 가져오지 못했을 때 사용할 기본값들입니다.
  final Map<String, dynamic> _defaults = {
    _apiUrlKey: 'https://museumhunter.kr/museum',
    _naverMapApiKey: '', // API 키는 보안을 위해 비워둡니다.
    _naverClientIdKey: 'bG7Uu0Jfcbin_kVtK9Mr',
    _naverClientSecretKey: 'rYdNETvOep',
    _isAdVisibleKey: true,
    _kakaoNativeAppKey: '',
    _termsUrlKey:
        'https://isnow890.notion.site/1aef7a23a75a80c8a838f1efee7b4dbf?pvs=74',
    _privacyUrlKey:
        'https://isnow890.notion.site/1aef7a23a75a80bfb248c0fd5b6adcac?pvs=74',
    _testIdKey: 'testme@test.com',
    _testPasswordKey: 'testme!',
    _reportWrongPlaceInformationUrlKey: '',
    _requestAddNewPlaceUrlKey: '',
    _admobAppIdIosKey: 'ca-app-pub-5137513608887921~2868749995',
    _apiKey:
        '9a8b7c6d5e4f123456789012345678901234567890abcdef0123456789abcdef02',
    _geminiApiKey: '', // Gemini API 키는 보안을 위해 비워둡니다.
    _googleMapsWebKey:
        'AIzaSyAjMaG-MN6zrihUi5XN7XYUKQVUW5XiU_o', // Google Maps JavaScript API 키
    _aladinUsedOnlineUrlKey:
        'https://www.aladin.co.kr/search/wsearchresult.aspx?SearchTarget=UsedStore&SearchWord=',
    _aladinUsedStoreUrlKey:
        'https://www.aladin.co.kr/search/wsearchresult.aspx?SearchTarget=Used&SearchWord=',
    _yes24UsedOnlineUrlKey:
        'https://www.yes24.com/Product/Search?domain=USED_GOODS&query=',
    _yes24UsedStoreUrlKey:
        'https://www.yes24.com/Product/Search?domain=STORE&query=',
    // 광고 유닛 기본값은 빈 값으로 두고 코드에서 테스트 ID로 폴백

    // Upgrader 관련 기본값들 - 단순 버전 관리
    _minVersionKey: '1.0.0',
    _latestVersionKey: '1.0.7',
    _forceUpdateKey: false,
    _updateReleaseNotesKey: '새로운 기능이 추가되고, 여러가지 개선이 이루어졌어요!',
    _androidStoreUrlKey: '',
    _iosStoreUrlKey: '', // Museum Hunter iOS App Store URL
    _maintenanceMessageKey: '', // 정기점검 메시지(비어있으면 미노출)
  };

  /// Remote Config 서비스를 초기화합니다.
  ///
  /// 앱 시작 시 호출되어야 하며, 캐시를 먼저 로드한 후 백그라운드에서 최신 값을 가져옵니다.
  Future<void> initialize() async {
    try {
      // 1. 서버에서 값을 가져오지 못할 경우를 대비해 기본값을 설정합니다.
      await _remoteConfig.setDefaults(_defaults);

      // 2. 캐시된 값을 먼저 로드 (즉시 앱 사용 가능)
      final cacheLoaded = await _loadFromCache();

      if (kDebugMode) {
        print('Remote Config cache loaded: $cacheLoaded');
        if (cacheLoaded) {
          print('Using cached config - app ready immediately');
        }
      }

      // 3. 서버로부터 값을 가져오는 주기와 타임아웃을 설정합니다.
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 1), // 1초 타임아웃
          minimumFetchInterval: kDebugMode
              ? const Duration(seconds: 10)
              : const Duration(hours: 1),
        ),
      );

      // 4. 백그라운드에서 서버로부터 최신 값을 가져옵니다 (non-blocking)
      _fetchAndActivate().then((updated) {
        if (updated) {
          _saveToCache(); // 업데이트되면 캐시 저장
          if (kDebugMode) {
            print('Remote Config updated from server and cached');
            print('API URL: $apiUrl');
          }
        }
      }).catchError((e) {
        if (kDebugMode) {
          print('Remote Config fetch failed (using cache): $e');
        }
      });

      if (kDebugMode) {
        print('Remote Config initialized successfully');
        print('API URL: $apiUrl');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Remote Config initialization failed: $e');
      }
    }
  }

  /// 서버로부터 최신 구성 값을 가져와 앱에 적용(활성화)합니다.
  Future<bool> _fetchAndActivate() async {
    try {
      final bool updated = await _remoteConfig.fetchAndActivate();
      if (kDebugMode) {
        print('Remote Config fetch and activate: $updated');
      }
      return updated;
    } catch (e) {
      if (kDebugMode) {
        print('Remote Config fetch failed: $e');
      }
      return false;
    }
  }

  /// 필요할 때 수동으로 최신 구성 값을 가져오도록 요청합니다.
  Future<bool> refresh() async {
    return await _fetchAndActivate();
  }

  /// 캐시에서 Remote Config 값을 로드합니다.
  Future<bool> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(StorageKeys.remoteConfigCache);

      if (cachedJson == null || cachedJson.isEmpty) {
        return false;
      }

      final Map<String, dynamic> cachedData =
          json.decode(cachedJson) as Map<String, dynamic>;

      // 캐시된 값을 기본값으로 설정
      await _remoteConfig.setDefaults(cachedData);

      if (kDebugMode) {
        final timestamp = prefs.getInt(StorageKeys.remoteConfigCacheTimestamp) ?? 0;
        final cacheAge = DateTime.now().millisecondsSinceEpoch - timestamp;
        print('Cache age: ${cacheAge ~/ 1000}s');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Failed to load cache: $e');
      }
      return false;
    }
  }

  /// 현재 Remote Config 값을 캐시에 저장합니다.
  Future<void> _saveToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 현재 모든 Remote Config 값을 Map으로 변환
      final Map<String, dynamic> configData = {};

      for (final key in _defaults.keys) {
        final defaultValue = _defaults[key];
        final remoteValue = _remoteConfig.getValue(key);

        // 기본값의 타입에 따라 적절히 저장
        if (defaultValue is bool) {
          configData[key] = remoteValue.asBool();
        } else if (defaultValue is int) {
          configData[key] = remoteValue.asInt();
        } else if (defaultValue is double) {
          configData[key] = remoteValue.asDouble();
        } else {
          // String 또는 기타 타입은 문자열로 저장
          configData[key] = remoteValue.asString();
        }
      }

      await prefs.setString(StorageKeys.remoteConfigCache, json.encode(configData));
      await prefs.setInt(
        StorageKeys.remoteConfigCacheTimestamp,
        DateTime.now().millisecondsSinceEpoch,
      );

      if (kDebugMode) {
        print('Remote Config cached successfully (${configData.length} keys)');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to save cache: $e');
      }
    }
  }

  /// 로컬 개발 환경에서 `localhost` 또는 `127.0.0.1`로 된 URL을
  /// Android 에뮬레이터가 인식할 수 있는 `10.0.2.2`로 변환합니다.
  /// iOS 시뮬레이터에서는 localhost가 정상 동작하므로 플랫폼별 처리합니다.
  String _convertUrlForPlatform(String url) {
    if (Platform.isAndroid) {
      return url
          .replaceAll('localhost', '10.0.2.2')
          .replaceAll('127.0.0.1', '10.0.2.2');
    }
    // iOS에서는 localhost를 그대로 사용
    return url;
  }

  // --- Getters for Remote Config Values ---

  /// 백엔드 API의 기본 URL을 반환합니다.
  String get apiUrl =>
      _convertUrlForPlatform(_remoteConfig.getString(_apiUrlKey));

  /// 네이버 지도 API 키를 반환합니다.
  String get naverMapApiKey => _remoteConfig.getString(_naverMapApiKey);

  /// 네이버 서비스 연동을 위한 클라이언트 ID를 반환합니다.
  String get naverClientId => _remoteConfig.getString(_naverClientIdKey);

  /// 네이버 서비스 연동을 위한 클라이언트 시크릿을 반환합니다.
  String get naverClientSecret =>
      _remoteConfig.getString(_naverClientSecretKey);

  /// 광고 표시 여부를 결정하는 boolean 값을 반환합니다.
  bool get isAdVisible => _remoteConfig.getBool(_isAdVisibleKey);

  /// 서비스 이용약관 페이지의 URL을 반환합니다.
  String get termsUrl => _remoteConfig.getString(_termsUrlKey);

  /// 개인정보 처리방침 페이지의 URL을 반환합니다.
  String get privacyUrl => _remoteConfig.getString(_privacyUrlKey);

  /// 테스트용 계정 ID를 반환합니다.
  String get testId => _remoteConfig.getString(_testIdKey);

  /// 테스트용 계정 비밀번호를 반환합니다.
  String get testPassword => _remoteConfig.getString(_testPasswordKey);

  /// 장소 정보 오류 제보 페이지의 URL을 반환합니다.
  String get reportWrongPlaceInformationUrl =>
      _remoteConfig.getString(_reportWrongPlaceInformationUrlKey);

  /// 새로운 장소 추가 요청 페이지의 URL을 반환합니다.
  String get requestAddNewPlaceUrl =>
      _remoteConfig.getString(_requestAddNewPlaceUrlKey);

  /// iOS용 AdMob 앱 ID를 반환합니다.
  String get admobAppIdIos => _remoteConfig.getString(_admobAppIdIosKey);

  /// iOS용 배너 광고 단위 ID를 반환합니다.
  String get iosBannerId => _remoteConfig.getString('ios_banner_id');

  /// Android용 배너 광고 단위 ID를 반환합니다.
  String get androidBannerId => _remoteConfig.getString('android_banner_id');

  /// 내부 API 통신에 사용될 수 있는 공용 API 키를 반환합니다.
  String get apiKey => _remoteConfig.getString('api_key');

  /// 광고 단위 ID 조회 (플랫폼별 키 접미사 자동 적용)
  /// 키 규칙: ad_unit_<placement>_android | ad_unit_<placement>_ios
  String adUnitId(String placement) {
    final platform = Platform.isAndroid ? 'android' : 'ios';
    final key = 'ad_unit_${placement}_$platform';
    return _remoteConfig.getString(key);
  }

  // --- Upgrader 관련 Getters - 플랫폼별로만 관리 ---

  /// 강제 업데이트가 필요한 최소 앱 버전을 반환합니다.
  String get minVersion => _remoteConfig.getString(_minVersionKey);

  /// 스토어에 등록된 최신 앱 버전을 반환합니다.
  String get latestVersion => _remoteConfig.getString(_latestVersionKey);

  /// 현재 강제 업데이트가 필요한지 여부를 반환합니다.
  bool get forceUpdate => _remoteConfig.getBool(_forceUpdateKey);

  /// 업데이트 시 사용자에게 보여줄 릴리스 노트를 반환합니다.
  String get updateReleaseNotes =>
      _remoteConfig.getString(_updateReleaseNotesKey);

  /// Android Play Store URL을 반환합니다.
  String get androidStoreUrl => _remoteConfig.getString(_androidStoreUrlKey);

  /// iOS App Store URL을 반환합니다.
  String get iosStoreUrl => _remoteConfig.getString(_iosStoreUrlKey);

  /// 정기점검 메시지(비어있지 않으면 점검 다이얼로그 표시 후 앱 종료)
  String get maintenanceMessage =>
      _remoteConfig.getString(_maintenanceMessageKey);

  /// Kakao Native App Key
  String get kakaoNativeAppKey => _remoteConfig.getString(_kakaoNativeAppKey);

  /// Gemini AI API 키를 반환합니다.
  String get geminiApiKey => _remoteConfig.getString(_geminiApiKey);

  /// Google Maps JavaScript API 키를 반환합니다. (웹뷰 Street View용)
  String get googleMapsWebKey => _remoteConfig.getString(_googleMapsWebKey);

  String get aladinUsedOnlineUrl =>
      _remoteConfig.getString(_aladinUsedOnlineUrlKey);

  String get aladinUsedStoreUrl =>
      _remoteConfig.getString(_aladinUsedStoreUrlKey);

  String get yes24UsedOnlineUrl =>
      _remoteConfig.getString(_yes24UsedOnlineUrlKey);

  String get yes24UsedStoreUrl =>
      _remoteConfig.getString(_yes24UsedStoreUrlKey);

  /// 현재 적용된 모든 Remote Config 설정 값을 Map 형태로 반환합니다. (주로 디버깅용)
  Map<String, dynamic> getAllConfigs() {
    return {
      'api_url': apiUrl,
      'naver_map_api_key': naverMapApiKey,
      'naver_client_id': naverClientId,
      'naver_client_secret': naverClientSecret,
      'is_ad_visible': isAdVisible,
      'terms_url': termsUrl,
      'privacy_url': privacyUrl,
      'test_id': testId,
      'test_password': testPassword,
      'report_wrong_place_information_url': reportWrongPlaceInformationUrl,
      'request_add_new_place_url': requestAddNewPlaceUrl,
      'admob_app_id_ios': admobAppIdIos,
      'banner_id_ios_1': iosBannerId,
      'banner_id_android_1': androidBannerId,
      'api_key': apiKey,
      'gemini_api_key': geminiApiKey,
      'google_maps_web_key': googleMapsWebKey,
      'aladin_used_online_url': aladinUsedOnlineUrl,
      'aladin_used_store_url': aladinUsedStoreUrl,
      'yes24_used_online_url': yes24UsedOnlineUrl,
      'yes24_used_store_url': yes24UsedStoreUrl,
      // Upgrader 설정들
      'min_version': minVersion,
      'latest_version': latestVersion,
      'force_update': forceUpdate,
      'update_release_notes': updateReleaseNotes,
      'android_store_url': androidStoreUrl,
      'ios_store_url': iosStoreUrl,
      'maintenance_message': maintenanceMessage,
    };
  }
}
