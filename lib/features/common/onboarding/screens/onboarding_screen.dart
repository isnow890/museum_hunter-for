import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/buttons/common/button.dart';
import '../providers/onboarding_provider.dart';
import '../../../../core/ui/dialogs/app_dialogs.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/services/permission/permission_notifier_provider.dart';
import '../../../../core/services/location/my_location_notifier_provider.dart';
import '../../../../core/ui/layouts/default_layout.dart';
import '../../../../gen/assets.gen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.showPermissionDialog = false});

  /// 권한 다이얼로그 표시 여부 (첫 설치시에만 true)
  final bool showPermissionDialog;

  static String get routeName => 'onboarding';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _permissionDialogShown = false;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: '국가가 운영하는\n박물관과 과학관을 소개해요!',
      description: '정부에서 운영하는 박물관, 천문대, 과학관 등\n신뢰할 수 있는 교육 시설들을 만나보세요',
      imagePath: Assets.images.common.onboarding.first.path,
    ),
    OnboardingPage(
      title: 'AI가 우리 아이에게 딱 맞는\n박물관을 추천해드려요',
      description: '자녀의 관심사를 등록하면\nAI가 맞춤 전시 정보와 관람 팁을 제공해요',
      imagePath: Assets.images.common.onboarding.second.path,
    ),
    OnboardingPage(
      title: '책과 도서관과 함께!',
      description: '도서관별 인기도서와 대출 현황을\n한눈에 확인하고 예약까지 한 번에!',
      imagePath: Assets.images.common.onboarding.third.path,
    ),
    // OnboardingPage(
    //   title: '즐겨찾기로\n빠르게 접근하세요',
    //   description: '자주 방문하는 박물관을 즐겨찾기에 추가하고\n빠르게 정보를 확인해보세요',
    //   imagePath: 'assets/images/common/icons/app_icon.png',
    // ),
  ];

  @override
  void initState() {
    super.initState();
    // showPermissionDialog가 true일 때만 권한 요청 다이얼로그 표시 (첫 설치시)
    if (widget.showPermissionDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_permissionDialogShown) {
          _showPermissionDialog();
        }
      });
    }

    // 온보딩 이미지 프리캐시로 첫 표시 성능 개선
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final page in _pages) {
        precacheImage(AssetImage(page.imagePath), context);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    if (widget.showPermissionDialog) {
      // 첫 설치시에만 isFirstLaunch 설정
      final service = ref.read(onboardingServiceProvider);
      await service.setFirstLaunchCompleted();

      // provider 캐시 무효화하여 새로운 값을 읽도록 함
      ref.invalidate(isFirstLaunchProvider);

      if (mounted) {
        // 온보딩 완료 후 홈 화면으로 바로 이동 (스플래시 경유 제거로 리다이렉트 루프 방지)
        context.go('/');
      }
    } else {
      // 앱 사용법에서 접근한 경우 이전 화면으로 돌아가기
      if (mounted) {
        context.pop();
      }
    }
  }

  Future<void> _showPermissionDialog() async {
    if (!mounted || _permissionDialogShown) return;

    _permissionDialogShown = true;
    // showing permission dialog from onboarding

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PermissionRequestDialog(
        appName: '박물관 사냥꾼',
        permissions: [
          PermissionItem(
            icon: Icons.location_on,
            title: '위치',
            description: '현 위치 기반 박물관 정보 제공',
          ),
          PermissionItem(
            icon: Icons.notifications,
            title: '알림',
            description: '실시간 예매 정보 및 미리 알림 제공',
          ),
        ],
        onConfirm: () async {
          // 권한 요청 처리
          try {
            final permissionNotifier = ref.read(
              permissionNotifierProvider.notifier,
            );
            await permissionNotifier.requestAllPermissions();

            // 위치 권한이 허용된 경우 위치 정보 갱신
            final locationStatus = await Permission.location.status;
            if (locationStatus == PermissionStatus.granted && mounted) {
              try {
                final locationNotifier = ref.read(
                  myLocationNotifierProvider.notifier,
                );
                await locationNotifier.refreshAfterPermissionGranted();
              } catch (e) {
                debugPrint('위치 정보 갱신 실패: $e');
              }
            }
          } catch (e) {
            debugPrint('권한 요청 실행 중 오류: $e');
          }
        },
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return DefaultLayout.noAppBar(
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(), // 스와이프 비활성화
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemCount: _pages.length,
              itemBuilder: (context, index) {
                return _buildOnboardingPage(_pages[index], theme);
              },
            ),
          ),
          _buildBottomSection(theme),
        ],
      ),
    );
  }

  Widget _buildOnboardingPage(OnboardingPage page, AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        children: [
          const SizedBox(height: 60),

          // 제목
          Text(
            page.title,
            style: theme.typo.headline1.copyWith(
              fontWeight: FontWeight.bold,
              height: 1.3,
              color: theme.color.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 24),

          // 설명
          Text(
            page.description,
            style: theme.typo.subtitle1.copyWith(
              color: theme.color.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 24),

          // 이미지 (가변적 크기로 변경)
          Flexible(
            child: Image.asset(
              page.imagePath,
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildBottomSection(AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        children: [
          _buildPageIndicator(theme),
          const SizedBox(height: 32),
          _buildActionButtons(theme),
        ],
      ),
    );
  }

  Widget _buildPageIndicator(AppTheme theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _pages.length,
        (index) => AnimatedContainer(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _currentPage == index ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? theme.color.textPrimary
                : theme.color.hintBackground,
            borderRadius: BorderRadius.circular(4),
          ),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
        ),
      ),
    );
  }

  Widget _buildActionButtons(AppTheme theme) {
    return Row(
      children: [
        // 첫 페이지가 아닐 때만 이전 버튼 표시
        if (_currentPage > 0)
          Button(
            type: ButtonType.flat,

            text: '이전',
            color: theme.color.textSecondary,
            onPressed: _previousPage,
          ),

        // 첫 페이지이고 마지막 페이지가 아닐 때만 건너뛰기 버튼 표시
        // if (_currentPage == 0 && _currentPage < _pages.length - 1)
        //   TextButton(
        //     onPressed: _skipOnboarding,
        //     child: Text(
        //       '건너뛰기',
        //       style: theme.typo.body1.copyWith(
        //         color: theme.color.textSecondary,
        //       ),
        //     ),
        //   ),
        const Spacer(),
        Button(
          text: _currentPage == _pages.length - 1 ? '시작하기' : '다음',
          onPressed: _nextPage,
          type: ButtonType.flat,
          color: theme.color.textPrimary,
        ),
      ],
    );
  }
}

class OnboardingPage {
  final String title;
  final String description;
  final String imagePath;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.imagePath,
  });
}
