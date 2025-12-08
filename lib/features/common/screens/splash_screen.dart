import '../../../core/theme/foundation/app_theme.dart';
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../../core/services/update/app_update_service.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../core/constants/app_messages.dart';
import '../providers/region_provider.dart';
import '../providers/splash_provider.dart';
import '../../../core/services/permission/permission_notifier_provider.dart';
import '../../auth/providers/auth_notifier_provider.dart';
import '../../mypage/providers/child_profile_provider.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../library/providers/library_provider.dart';
import '../../../gen/assets.gen.dart';
import '../models/regions.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  static String get routeName => 'splash';

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  bool _isInitialized = false;
  late DateTime _flowStartTime;
  bool _isImageReady = false;
  String _loadingMessage = '앱을 준비하는 중입니다...';
  late final String _splashQuote;
  late final String _splashImage;

  @override
  void initState() {
    super.initState();
    _initAnimation();
    // Pick one encouraging quote per app start
    _splashQuote =
        AppMessages.encouragingQuotes[Random().nextInt(
          AppMessages.encouragingQuotes.length,
        )];
    // Pick one random splash image per app start (flutter_gen)
    final splashImages = Assets.images.splash.values;
    _splashImage = splashImages[Random().nextInt(splashImages.length)].path;
    final binding = WidgetsBinding.instance;
    binding.deferFirstFrame();
    // 이미지 프리캐시 완료 후 스플래시 플로우 시작
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await _precacheSplashImage();
      } finally {
        binding.allowFirstFrame();
      }
      if (!mounted) return;
      _flowStartTime = DateTime.now();
      await _startSplashFlow();
    });
  }

  void _initAnimation() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 1.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _controller.forward();
  }

  Future<void> _startSplashFlow() async {
    if (!mounted) return;

    try {
      final splashNotifier = ref.read(splashCompletedProvider.notifier);

      // 이미 완료된 경우 중복 실행 방지
      if (ref.read(splashCompletedProvider)) {
        debugPrint('🔄 [SPLASH] Already completed, skipping');
        return;
      }

      debugPrint('🔄 [SPLASH] Starting sequence without reset');
      await _runSplashSequence(splashNotifier);
    } catch (e) {
      debugPrint('스플래시 초기화 오류: $e');
      if (mounted) {
        final splashNotifier = ref.read(splashCompletedProvider.notifier);
        splashNotifier.complete();
      }
    }
  }

  Future<void> _runSplashSequence(SplashCompleted splashNotifier) async {
    try {
      // Phase 1: Critical - Firebase Auth 확실히 확인
      setState(() {
        _loadingMessage = '로그인 상태를 확인하는 중...';
      });

      bool isAuthenticated = false;
      try {
        // 인증 상태를 확실히 기다림 (타임아웃 없이 완전히 완료될 때까지)
        isAuthenticated = await ref.read(authNotifierProvider.future);
        debugPrint('✅ [SPLASH] Auth 확인 완료: $isAuthenticated');
      } catch (e) {
        debugPrint('⚠️ [SPLASH] 인증 확인 중 오류: $e');
        // 실패해도 계속 진행 (비로그인 상태로 간주)
      }

      // 로그인 상태면 자녀 정보 확인 (로그인 시점에 이미 플래그가 설정되었으므로 여기서는 로그만 출력)
      if (isAuthenticated) {
        setState(() {
          _loadingMessage = '사용자 정보를 불러오는 중...';
        });

        try {
          // 자녀 프로필 로그만 출력 (플래그는 로그인 시점에 이미 설정됨)
          final childProfiles = ref.read(childProfileNotifierProvider);
          debugPrint('✅ [SPLASH] 자녀 프로필 확인: ${childProfiles.length}명');
        } catch (e) {
          debugPrint('⚠️ [SPLASH] 자녀 프로필 확인 중 오류: $e');
        }
      }

      // Complete splash after minimum display time
      setState(() {
        _isInitialized = true;
        _loadingMessage = '완료!';
      });
      await _ensureMinimumSplashTime();

      splashNotifier.complete(); // Navigate to main screen

      // Phase 2: Background loading (non-blocking)
      if (mounted) {
        unawaited(_loadBackgroundData());
      }
    } catch (e) {
      debugPrint('⚠️ 스플래시 에러: $e');
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        splashNotifier.complete();
      }
    }
  }

  /// Phase 2: Background data loading after splash completes
  Future<void> _loadBackgroundData() async {
    // await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    debugPrint('🔄 [BACKGROUND] Starting background data loading');

    try {
      // 1. Update check (non-blocking)
      AppUpdateService.instance.checkAndShowUpdateDialog(context).catchError((
        e,
      ) {
        debugPrint('⚠️ 업데이트 체크 실패: $e');
      });

      // 2. Check permissions silently (no dialog)
      final permissionState = ref.read(permissionNotifierProvider);
      if (!permissionState.hasValue) {
        final permissionNotifier = ref.read(
          permissionNotifierProvider.notifier,
        );
        await permissionNotifier.refreshLocationPermission();
        await permissionNotifier.refreshNotificationPermission();
      }

      // 3. Get location if permission granted
      final currentPermissionState = ref.read(permissionNotifierProvider);
      final locationStatus = currentPermissionState.hasValue
          ? currentPermissionState.value!.location
          : await Permission.location.status;

      if (locationStatus == PermissionStatus.granted) {
        ref.invalidate(myLocationNotifierProvider);
      }

      // 4. Load region and library data in parallel
      await Future.wait([
        ref.read(fetchRegionProvider.future).catchError((e) {
          debugPrint('⚠️ 지역 데이터 로드 실패: $e');
          return <FetchRegionResponse>[];
        }),
        ref.read(librarySyncProvider.notifier).sync().catchError((e) {
          debugPrint('⚠️ 도서관 데이터 동기화 실패: $e');
        }),
      ]);

      debugPrint('✅ [BACKGROUND] Background data loading complete');
    } catch (e) {
      debugPrint('⚠️ [BACKGROUND] Background loading error: $e');
    }
  }

  Future<void> _ensureMinimumSplashTime() async {
    final elapsed = DateTime.now().difference(_flowStartTime);
    const minimum = Duration(seconds: 1);
    if (elapsed < minimum) {
      await Future.delayed(minimum - elapsed);
    }
  }

  Future<void> _precacheSplashImage() async {
    try {
      await precacheImage(AssetImage(_splashImage), context);
    } catch (e) {
      debugPrint('⚠️ 스플래시 이미지 프리캐시 실패: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isImageReady = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return DefaultLayout.noAppBar(
      child: Stack(
        children: [
          _buildBackgroundImage(theme),
          _buildGradientOverlay(),
          _buildContent(theme),
        ],
      ),
    );
  }

  Widget _buildBackgroundImage(AppTheme theme) {
    return Positioned.fill(
      child: _isImageReady
          ? Image.asset(
              _splashImage,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            )
          : Container(color: theme.color.onSurface),
    );
  }

  Widget _buildGradientOverlay() {
    return Positioned.fill(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.transparent,
              Colors.black26,
              Colors.black54,
              Colors.black87,
            ],
            stops: [0.0, 0.4, 0.6, 0.8, 1.0],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(AppTheme theme) {
    return Positioned.fill(
      child: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              children: [
                const Expanded(flex: 3, child: SizedBox()),
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _buildLogo(),
                      const SizedBox(height: 24),
                      _buildQuoteText(theme),
                      const SizedBox(height: 32),
                      _buildLoadingSection(theme),
                      const SizedBox(height: 32),
                      _buildFooter(theme),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Assets.images.common.logo.museumHunterLetterWhite
        .image(height: 40, fit: BoxFit.contain);
  }

  Widget _buildQuoteText(AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Text(
        _splashQuote,
        textAlign: TextAlign.center,
        style: theme.typo.subtitle1.copyWith(
          color: theme.color.onPrimary,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildLoadingSection(AppTheme theme) {
    return Column(
      children: [
        const SizedBox(
          width: 24,
          height: 24,
          child: AppLoadingIndicator(type: AppLoadingType.dots),
        ),
        const SizedBox(height: 16),
        Text(
          _getLoadingText(),
          style: theme.typo.body1.copyWith(
            color: theme.color.onPrimary,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFooter(AppTheme theme) {
    return Text(
      '© 2025 yidaemullyu',
      textAlign: TextAlign.center,
      style: theme.typo.body2.copyWith(
        color: theme.color.onPrimary.withValues(alpha: 0.7),
        fontWeight: FontWeight.w500,
      ),
    );
  }

  String _getLoadingText() {
    if (_isInitialized) {
      return '잠시 후 시작합니다...';
    } else {
      return _loadingMessage;
    }
  }
}
