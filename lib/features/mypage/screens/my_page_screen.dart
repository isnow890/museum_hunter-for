import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/services/remote_config/remote_config_service.dart';
import '../../../core/services/update/app_update_service.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../auth/providers/global_notifier_provider.dart';
import '../../common/onboarding/screens/onboarding_screen.dart';
import '../../common/providers/scroll_controller_provider.dart';
import '../../common/screens/webpage_view_screen.dart';
import '../../auth/models/auth.dart';
import 'notice_screen.dart';
import 'widgets/menu_widgets.dart';
import 'widgets/mixins/my_page_actions_mixin.dart';
import 'widgets/sections/action_buttons_section.dart';
import 'widgets/sections/child_profile_section.dart';
import 'widgets/sections/notification_settings_section.dart';
import 'widgets/sections/profile_section.dart';
import 'widgets/sections/theme_settings_section.dart';

class MyPageScreen extends ConsumerStatefulWidget {
  const MyPageScreen({super.key});

  static String get routeName => 'my_page';

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MyPageScreenState();
}

class _MyPageScreenState extends ConsumerState<MyPageScreen>
    with MyPageActionsMixin {
  String _version = '';
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _loadVersion();
    _scrollController = ref.read(scrollControllerProvider(TabId.myPage));
  }

  Future<void> _loadVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _version = '${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('🏗️ [MyPageScreen] Building MyPageScreen');
    final theme = ref.watch(themeServiceProvider);
    return DefaultLayout.withTitle(
      title: '마이 페이지',
      layout: LayoutConfig(backgroundColor: theme.color.onSurface),
      child: _buildMyPage(theme),
    );
  }

  Widget _buildMyPage(theme) {
    final global = ref.watch(globalNotifierProvider);
    final isLoggedIn = global != null;

    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        children: [
          // 프로필 섹션
          Container(
            width: double.infinity,
            margin: EdgeInsets.fromLTRB(
              theme.spacing.large,
              theme.spacing.small,
              theme.spacing.large,
              theme.spacing.small,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.medium,
              vertical: theme.spacing.large,
            ),
            decoration: BoxDecoration(
              color: theme.color.cardBackground,
              borderRadius: theme.shape.lg,
            ),
            child: isLoggedIn
                ? ProfileSection(userData: global)
                : AppSkeletonizer(
                    child: ProfileSection(
                      userData: User(
                        uid: 'loading',
                        nickname: '로딩중입니다',
                        email: 'loading@example.com',
                        imageUrl: '',
                        provider: 'loading',
                      ),
                    ),
                  ),
          ),

          // 자녀 프로필 섹션 (로그인한 경우에만 표시)
          if (isLoggedIn) const ChildProfileSection(),

          // 앱 사용법 및 공지사항
          MenuGroup(
            items: [
              MenuItem(
                title: '앱 사용법',
                onTap: () => context.pushNamed(OnboardingScreen.routeName),
              ),
              MenuItem(
                title: '공지사항',
                onTap: () => context.pushNamed(NoticeScreen.routeName),
              ),
            ],
          ),

          // 알림 설정
          Container(
            margin: EdgeInsets.symmetric(
              horizontal: theme.spacing.large,
              vertical: theme.spacing.small,
            ),
            decoration: BoxDecoration(
              color: theme.color.cardBackground,
              borderRadius: theme.shape.lg,
            ),
            child: const NotificationSettingsSection(),
          ),

          // 지도 설정 - 마커 상세 라벨 옵션 제거로 섹션 숨김

          // 테마 설정
          Container(
            margin: EdgeInsets.symmetric(
              horizontal: theme.spacing.large,
              vertical: theme.spacing.small,
            ),
            decoration: BoxDecoration(
              color: theme.color.cardBackground,
              borderRadius: theme.shape.lg,
            ),
            child: const ThemeSettingsSection(),
          ),

          // 약관 메뉴
          MenuGroup(
            items: [
              MenuItem(
                title: '이용약관',
                onTap: () => context.pushNamed(
                  WebPageViewScreen.routeName,
                  queryParameters: {
                    'title': '이용약관',
                    'url': RemoteConfigService.instance.termsUrl,
                  },
                ),
              ),
              MenuItem(
                title: '개인정보처리방침',
                onTap: () => context.pushNamed(
                  WebPageViewScreen.routeName,
                  queryParameters: {
                    'title': '개인정보처리방침',
                    'url': RemoteConfigService.instance.privacyUrl,
                  },
                ),
              ),
            ],
          ),

          // 앱 공유 메뉴
          MenuGroup(
            items: [
              MenuItem(title: '앱 공유하기', onTap: shareApp),
              MenuItem(title: '앱 건의하기', onTap: openReview),
              MenuItem(title: '앱 평가하기', onTap: openReview),
            ],
          ),

          // 버전 정보
          MenuGroup(
            items: [
              MenuItem(
                title: '버전',
                trailing: _version,
                onTap: () async {
                  await AppUpdateService.instance.checkAndShowUpdateDialog(context);
                },
              ),
            ],
          ),

          // 디버그 메뉴 (디버그 모드에서만 표시)
          if (kDebugMode) ...[
            MenuGroup(
              items: [
                MenuItem(title: 'FCM 기본 테스트', onTap: handleTestFcmMessage),
                MenuItem(
                  title: 'FCM 예약 알림 테스트',
                  onTap: sendReservationTestMessage,
                ),
                MenuItem(
                  title: 'FCM 프로모션 알림 테스트',
                  onTap: sendPromotionTestMessage,
                ),
                MenuItem(
                  title: 'FCM 공지사항 알림 테스트',
                  onTap: sendNoticeTestMessage,
                ),
                MenuItem(title: 'FCM 토큰 정보 확인', onTap: showFcmTokenInfo),
              ],
            ),
          ],

          SizedBox(height: theme.spacing.extraLarge),

          // 액션 버튼들
          if (isLoggedIn)
            AuthActionButtonsSection(
              onLogout: handleLogout,
              onDeleteUser: handleDeleteUser,
            ),
          SizedBox(height: theme.spacing.extraLarge),
        ],
      ),
    );
  }
}
