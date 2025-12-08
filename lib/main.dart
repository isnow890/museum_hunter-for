import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart' as kakao;
import 'package:toastification/toastification.dart';
import 'dart:async';
import 'core/services/notification/push_notification_handler.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'core/router/providers/route_provider.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme/system_ui_overlay.dart';
import 'core/error/app_provider_observer.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/services/remote_config/remote_config_service.dart';
import 'core/exceptions/app_exception.dart';
import 'core/ui/dialogs/base_dialog.dart';
import 'core/ui/buttons/common/button.dart';
import 'core/utils/ios_backup_guard.dart';

final appInitializedProvider = StateProvider<bool>((ref) => false);

void main() async {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      await _initializeApp();

      // Flutter 프레임워크 에러도 Crashlytics로 전송 + AppException 메시지 로그
      FlutterError.onError = (FlutterErrorDetails details) {
        final error = details.exception;
        if (error is AppException) {
          debugPrint('[Global FlutterError] ${error.message}');
        } else {
          debugPrint('[Global FlutterError] 알 수 없는 오류: $error');
          if (details.stack != null) {
            debugPrint('[Global FlutterError][STACK]\n${details.stack}');
          }
        }
        FirebaseCrashlytics.instance.recordFlutterError(details);
      };

      final container = ProviderContainer(observers: [AppProviderObserver()]);
      await PushNotificationHandler().initialize(container: container);

      runApp(
        UncontrolledProviderScope(container: container, child: const MyApp()),
      );
    },
    (error, stack) {
      if (error is AppException) {
        debugPrint('[Global runZonedGuarded] ${error.message}');
      } else {
        debugPrint('[Global runZonedGuarded] 알 수 없는 오류: $error');
      }
      FirebaseCrashlytics.instance.recordError(error, stack);
    },
  );
}

Future<void> _initializeApp() async {
  try {
    await RemoteConfigService.instance.initialize();
    await initializeDateFormatting('ko_KR', null);

    // iOS: 백업 복원으로 남는 SharedPreferences를 초기화하는 가드
    await ensureIOSFreshInstallGuard();

    // Kakao SDK 초기화 (Remote Config에서 키 주입)
    try {
      final kakaoKey = RemoteConfigService.instance.kakaoNativeAppKey;
      if (kakaoKey.isNotEmpty) {
        kakao.KakaoSdk.init(nativeAppKey: kakaoKey);
      } else {
        debugPrint('Kakao Native App Key가 설정되지 않았습니다');
      }
    } catch (e) {
      debugPrint('Kakao SDK 초기화 실패: $e');
    }

    // Supabase 초기화 제거됨 - Firebase Auth로 마이그레이션 완료

    final initializationFutures = <Future<void>>[
      // SharedPreferences는 sharedPreferencesProvider가 첫 사용 시 자동 초기화됨
      // Orientation lock
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitDown,
        DeviceOrientation.portraitUp,
      ]),
      // AdMob 초기화 제거됨
      // MobileAds.instance.initialize().then((_) {}),
      // Crashlytics 설정
      FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode),
    ];

    // if (kDebugMode) {
    //   // 테스트 모드에서 네이티브 광고 validator 팝업 비활성화
    //   initializationFutures.add(
    //     MobileAds.instance.updateRequestConfiguration(
    //       RequestConfiguration(
    //         testDeviceIds: ['33BE2250B43518CCDA7DE426D04EE231'],
    //       ),
    //     ),
    //   );
    // }

    // Push 알림 초기화는 ProviderContainer 주입 후(main) 실행
    // 비동기 초기화 작업들을 기다리지 않고 진행 (앱 실행 속도 향상 및 행 걸림 방지)
    Future.wait(initializationFutures);

    print('그 다음');
  } catch (e, stack) {
    // 초기화 중 에러도 Crashlytics로 전송
    await FirebaseCrashlytics.instance.recordError(e, stack);
    debugPrint('앱 초기화 오류: $e');
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  bool _maintenanceShown = false;
  @override
  void initState() {
    super.initState();
    // WidgetsBindingObserver 추가하여 시스템 테마 변경 감지
    WidgetsBinding.instance.addObserver(this);

    // 앱 시작 시 테마 설정 로드
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(themeServiceProvider.notifier).loadFromPrefs();
      final initialTheme = ref.read(themeServiceProvider);
      _updateStatusBarStyle(
        initialTheme.brightness,
        initialTheme.color.cardBackground,
      );
    });
  }

  @override
  void dispose() {
    // Observer 제거
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    // 시스템 다크모드 변경 시 테마 서비스에 알림
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final themeService = ref.read(themeServiceProvider.notifier);

      // 현재 테마 모드가 'system'일 때만 실시간 적용
      if (themeService.themeMode == AppThemeMode.system) {
        // 시스템 밝기 변경을 즉시 반영하기 위해 강제로 다시 계산
        themeService.updateSystemTheme();
      }

      // 상태바 스타일 업데이트
      final currentTheme = ref.read(themeServiceProvider);
      _updateStatusBarStyle(
        currentTheme.brightness,
        currentTheme.color.cardBackground,
      );
    });
    super.didChangePlatformBrightness();
  }

  void _updateStatusBarStyle(Brightness brightness, Color navigationColor) {
    SystemChrome.setSystemUIOverlayStyle(
      buildSystemUiOverlayStyle(
        brightness: brightness,
        systemNavigationBarColor: navigationColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final appTheme = ref.watch(themeServiceProvider);
    final themeNotifier = ref.watch(themeServiceProvider.notifier);

    // 테마가 변경될 때마다 상태바 스타일 즉시 업데이트
    final overlayStyle = buildSystemUiOverlayStyle(
      brightness: appTheme.brightness,
      systemNavigationBarColor: appTheme.color.cardBackground,
    );

    // 즉시 적용
    SystemChrome.setSystemUIOverlayStyle(overlayStyle);

    // AnnotatedRegion에 의해 일관 적용되므로 추가 강제 트릭 제거

    return ToastificationWrapper(
      child: RefreshConfiguration(
        headerTriggerDistance: 80.0,
        footerTriggerDistance: 15.0,
        enableScrollWhenRefreshCompleted: true,
        enableLoadingWhenFailed: true,
        hideFooterWhenNotFull: true,
        enableBallisticLoad: true,
        enableScrollWhenTwoLevel: true,
        maxOverScrollExtent: 100,
        maxUnderScrollExtent: 0,
        child: MaterialApp.router(
          builder: (context, child) {
            // 앱이 완전히 초기화된 후 정기점검/업데이트 체크
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              // 1) 정기점검 우선 처리
              final maintenance =
                  RemoteConfigService.instance.maintenanceMessage;
              if (maintenance.isNotEmpty &&
                  !_maintenanceShown &&
                  context.mounted) {
                _maintenanceShown = true;
                await showBaseDialog(
                  context: context,
                  title: '점검 안내',
                  barrierDismissible: false,
                  content: Consumer(
                    builder: (context, ref, child) {
                      final theme = ref.watch(themeServiceProvider);
                      return Text(
                        maintenance,
                        style: theme.typo.body1.copyWith(
                          color: theme.color.textSecondary,
                        ),
                      );
                    },
                  ),
                  actions: [
                    Consumer(
                      builder: (context, ref, child) {
                        return Button(
                          text: '앱 종료',
                          onPressed: () {
                            Navigator.of(context).pop();
                            // OS별 종료
                            try {
                              if (Platform.isIOS) {
                                exit(0);
                              } else {
                                SystemNavigator.pop();
                              }
                            } catch (_) {
                              SystemNavigator.pop();
                            }
                          },
                        );
                      },
                    ),
                  ],
                );
                return;
              }
            });

            Widget wrappedChild = child ?? const SizedBox.shrink();

            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: overlayStyle,
              child: Container(
                color: appTheme.color.onSurface,
                child: wrappedChild,
              ),
            );
          },
          routerConfig: router,
          theme: themeNotifier.themeData,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
