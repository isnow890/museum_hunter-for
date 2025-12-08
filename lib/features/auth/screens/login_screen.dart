import 'dart:io';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/res/res.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../common/screens/webpage_view_screen.dart';
import '../providers/auth_notifier_provider.dart';
import '../../../core/services/remote_config/remote_config_service.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/constants/app_messages.dart';
import '../../../gen/assets.gen.dart';
import '../../home/screens/home_screen.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});
  static String get routeName => 'login';

  /// 랜덤 응원 문구를 가져옵니다
  static String get _randomQuote =>
      AppMessages.encouragingQuotes[Random().nextInt(
        AppMessages.encouragingQuotes.length,
      )];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _setupAuthListener(context, ref);
    final theme = ref.watch(themeServiceProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.goNamed(HomeScreen.routeName);
      },
      child: DefaultLayout(
        appBar: _buildAppBar(context, theme),
        layout: LayoutConfig(backgroundColor: theme.color.onSurface),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLogoSection(context, ref, theme),
                  SizedBox(height: theme.spacing.large),
                  _buildQuoteSection(theme),
                  SizedBox(height: theme.spacing.large),
                  _buildSocialLoginButtons(ref, theme),
                  SizedBox(height: theme.spacing.large),
                  _buildSkipButton(context, theme),
                  SizedBox(height: theme.spacing.extraLarge),
                  _buildTermsAndPrivacy(context, theme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _setupAuthListener(BuildContext context, WidgetRef ref) {
    ref.listen(authNotifierProvider, (previous, next) {
      debugPrint(
        '🔍 Login screen auth state changed: ${previous?.valueOrNull} -> ${next.valueOrNull}',
      );
      if (previous?.valueOrNull == false && next.valueOrNull == true) {
        debugPrint('✅ Login success detected, showing toast');
      }
    });
  }

  AppBarConfig _buildAppBar(BuildContext context, AppTheme theme) {
    return AppBarConfig(
      canBack: true,
      leading: IconButton(
        icon: Icon(Icons.close, color: theme.color.textPrimary),
        onPressed: () {
          context.goNamed(HomeScreen.routeName);
        },
      ),
    );
  }

  Widget _buildLogoSection(BuildContext context, WidgetRef ref, AppTheme theme) {
    return Column(
      children: [
        GestureDetector(
          key: const Key('login_logo_test'),
          onLongPress: () async {
            await ref.read(authNotifierProvider.notifier).signInForReview();
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Assets.images.states.nice.image(
              width: MediaQuery.of(context).size.width * 0.5,
            ),
          ),
        ),
        const SizedBox(height: 20),
        (theme.brightness == Brightness.dark
                ? Assets.images.common.logo.museumHunterLetterWhite
                : Assets.images.common.logo.museumHunterLetterBlack)
            .image(width: 150),
      ],
    );
  }

  Widget _buildQuoteSection(AppTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Text(
        _randomQuote,
        textAlign: TextAlign.center,
        style: theme.typo.subtitle1.copyWith(
          color: theme.color.textSecondary,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildSocialLoginButtons(WidgetRef ref, AppTheme theme) {
    return Column(
      children: [
        _buildKakaoButton(ref, theme),
        SizedBox(height: theme.spacing.small),
        _buildGoogleButton(ref, theme),
        if (Platform.isIOS) ...[
          SizedBox(height: theme.spacing.small),
          _buildAppleButton(ref, theme),
        ],
      ],
    );
  }

  Widget _buildKakaoButton(WidgetRef ref, AppTheme theme) {
    return _buildWrapButton(
      Button(
        backgroundColor: Palette.kakao,
        color: Colors.black87,
        onPressed: () async {
          await ref.read(authNotifierProvider.notifier).signInWithKakao();
        },
        text: '카카오로 로그인',
        pngPath: Assets.images.auth.providers.kakao.path,
      ),
    );
  }

  Widget _buildGoogleButton(WidgetRef ref, AppTheme theme) {
    return _buildWrapButton(
      Button(
        backgroundColor: theme.color.textPrimary,
        onPressed: () async {
          await ref.read(authNotifierProvider.notifier).signInWithGoogle();
        },
        text: '구글로 로그인',
        color: theme.brightness == Brightness.dark
            ? theme.color.textPrimary
            : theme.color.onPrimary,
        pngPath: Assets.images.auth.providers.google.path,
      ),
    );
  }

  Widget _buildAppleButton(WidgetRef ref, AppTheme theme) {
    return _buildWrapButton(
      Button(
        backgroundColor: Colors.black87,
        onPressed: () async {
          await ref.read(authNotifierProvider.notifier).signInWithApple();
        },
        text: '애플로 로그인',
        borderColor: theme.brightness == Brightness.dark ? Colors.white : null,
        color: theme.color.onPrimary,
        pngPath: Assets.images.auth.providers.apple.path,
      ),
    );
  }

  Widget _buildSkipButton(BuildContext context, AppTheme theme) {
    return Button(
      type: ButtonType.flat,
      text: '나중에 하기',
      color: theme.color.textSecondary,
      onPressed: () {
        context.goNamed(HomeScreen.routeName);
      },
    );
  }

  Widget _buildTermsAndPrivacy(BuildContext context, AppTheme theme) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: theme.typo.body2.copyWith(color: theme.color.textSecondary),
        children: [
          const TextSpan(text: '로그인 시 '),
          _buildTermsLink(context, theme),
          const TextSpan(text: '과 '),
          _buildPrivacyLink(context, theme),
          const TextSpan(text: '에 동의하게 됩니다'),
        ],
      ),
    );
  }

  TextSpan _buildTermsLink(BuildContext context, AppTheme theme) {
    return TextSpan(
      text: '이용약관',
      style: theme.typo.body2.copyWith(
        color: theme.color.primary,
        decoration: TextDecoration.underline,
      ),
      recognizer: TapGestureRecognizer()
        ..onTap = () => _openWebPage(
              context,
              '이용약관',
              RemoteConfigService.instance.termsUrl,
            ),
    );
  }

  TextSpan _buildPrivacyLink(BuildContext context, AppTheme theme) {
    return TextSpan(
      text: '개인정보 처리방침',
      style: theme.typo.body2.copyWith(
        color: theme.color.primary,
        decoration: TextDecoration.underline,
      ),
      recognizer: TapGestureRecognizer()
        ..onTap = () => _openWebPage(
              context,
              '개인정보처리방침',
              RemoteConfigService.instance.privacyUrl,
            ),
    );
  }

  void _openWebPage(BuildContext context, String title, String url) {
    try {
      context.pushNamed(
        WebPageViewScreen.routeName,
        queryParameters: {'title': title, 'url': url},
      );
    } catch (e) {
      debugPrint('🔴 Navigation failed: $e');
      showAppError(context, '페이지를 열 수 없습니다: $e');
    }
  }

  Widget _buildWrapButton(Widget widget) {
    return SizedBox(width: double.infinity, height: 50, child: widget);
  }
}
