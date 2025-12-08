import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ui/buttons/common/button.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../../../gen/assets.gen.dart';

/// 로그인 프롬프트 컨텍스트 타입
enum LoginPromptContext {
  reservationAlerts(
    '예약 알림을 받아보세요',
    '관심있는 박물관의 예약 시작을 놓치지 마세요!',
    Icons.notifications_outlined,
  ),
  favorites('즐겨찾기로 편리하게', '마음에 드는 박물관을 저장하고 빠르게 찾아보세요!', Icons.favorite_border),
  personalFeatures(
    '개인 맞춤 기능을 사용해보세요',
    '즐겨찾기, 가본곳 기록 등 개인화 서비스를 이용해보세요!',
    Icons.person_outline,
  ),
  myPage('나만의 박물관 경험', '개인 맞춤 설정과 특별한 서비스를 이용해보세요!', Icons.person_outline),
  general('로그인하고 더 많은 혜택을', '개인화된 박물관 추천과 알림 서비스를 받아보세요!', Icons.login);

  const LoginPromptContext(this.title, this.subtitle, this.icon);

  final String title;
  final String subtitle;
  final IconData icon;
}

/// 재사용 가능한 로그인 프롬프트 위젯
class LoginPromptWidget extends ConsumerWidget {
  const LoginPromptWidget({
    super.key,
    this.context = LoginPromptContext.general,
    this.customTitle,
    this.customSubtitle,
    this.customIcon,
    this.showCancelButton = false,
    this.onCancel,
    this.onLoginPressed,
    this.height,
    this.padding,
    this.hasBackground = true,
    this.imageAssetPath,
  });

  /// 프롬프트 컨텍스트 (기본 메시지 및 아이콘)
  final LoginPromptContext context;

  /// 커스텀 제목 (null이면 context의 기본값 사용)
  final String? customTitle;

  /// 커스텀 부제목 (null이면 context의 기본값 사용)
  final String? customSubtitle;

  /// 커스텀 아이콘 (null이면 context의 기본값 사용)
  final IconData? customIcon;

  /// 취소/나중에 하기 버튼 표시 여부
  final bool showCancelButton;

  /// 취소 버튼 클릭 콜백
  final VoidCallback? onCancel;

  /// 로그인 버튼 클릭 콜백 (null이면 기본 로그인 화면으로 이동)
  final VoidCallback? onLoginPressed;

  /// 위젯 높이 (null이면 자동 크기)
  final double? height;

  /// 내부 패딩 (null이면 기본값 사용)
  final EdgeInsets? padding;

  final bool? hasBackground;

  /// 상단 이미지 경로 (null이면 기본 Assets.images.auth.welcome.path)
  final String? imageAssetPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final title = customTitle ?? this.context.title;
    final subtitle = customSubtitle ?? this.context.subtitle;
    final defaultPadding = padding ?? EdgeInsets.all(theme.spacing.large);

    Widget content = Container(
      width: double.infinity,
      height: height,
      padding: defaultPadding,
      decoration: hasBackground == true
          ? BoxDecoration(
              color: theme.color.surface,
              borderRadius: theme.shape.lg,
              border: Border.all(color: theme.color.accentLightGray, width: 1),
            )
          : null,
      child: Column(
        mainAxisAlignment: height != null
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        mainAxisSize: height != null ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Image.asset(
            imageAssetPath ?? Assets.images.auth.welcome.path,
            width: 150,
            height: 150,
            fit: BoxFit.contain,
          ),
          SizedBox(height: theme.spacing.medium),
          Text(
            title,
            style: theme.typo.subtitle1.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.color.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            subtitle,
            style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: theme.spacing.large),
          _buildButtons(context, theme),
        ],
      ),
    );

    return content;
  }

  Widget _buildButtons(BuildContext context, AppTheme theme) {
    if (showCancelButton) {
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: Button(
              type: ButtonType.flat,
              text: '나중에',
              color: theme.color.textSecondary,
              onPressed: onCancel ?? () => Navigator.of(context).pop(),
            ),
          ),
          SizedBox(width: theme.spacing.medium),
          Expanded(flex: 4, child: _buildLoginButton(context, theme)),
        ],
      );
    } else {
      return SizedBox(
        width: double.infinity,
        child: _buildLoginButton(context, theme),
      );
    }
  }

  Widget _buildLoginButton(BuildContext context, AppTheme theme) {
    return Button(
      text: '로그인하기',
      onPressed:
          onLoginPressed ?? () => context.pushNamed(LoginScreen.routeName),
    );
  }
}
