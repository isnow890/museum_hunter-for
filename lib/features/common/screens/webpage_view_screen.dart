import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/buttons/common/button.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';

class WebPageViewScreen extends ConsumerStatefulWidget {
  static String get routeName => 'web';

  const WebPageViewScreen({required this.title, required this.url, super.key});

  final String url;
  final String title;

  @override
  ConsumerState createState() => _WebPageViewScreenState();
}

class _WebPageViewScreenState extends ConsumerState<WebPageViewScreen> {
  final GlobalKey webViewKey = GlobalKey();
  InAppWebViewController? _webViewController;
  double progress = 0;
  String? errorMessage;
  bool canGoBack = false;
  bool canGoForward = false;

  @override
  void initState() {
    super.initState();
    // init
  }

  Future<void> _updateNavigationState() async {
    if (_webViewController == null) return;

    final back = await _webViewController!.canGoBack();
    final forward = await _webViewController!.canGoForward();

    if (mounted) {
      setState(() {
        canGoBack = back;
        canGoForward = forward;
      });
    }
  }

  Future<bool> _onWillPop() async {
    if (_webViewController == null) {
      return true;
    }
    if (await _webViewController!.canGoBack()) {
      _webViewController!.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        final shouldPop = await _onWillPop();
        if (!shouldPop) return;
        if (!didPop && mounted) Navigator.of(context).maybePop();
      },
      child: DefaultLayout.withTitle(
        title: widget.title,
        canBack: true,
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      _buildWebView(),
                      _buildProgressIndicator(theme),
                    ],
                  ),
                ),
                _buildNavigationBar(context, theme),
              ],
            ),
            if (errorMessage != null) _buildErrorWidget(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildWebView() {
    return InAppWebView(
      key: webViewKey,
      initialUrlRequest: URLRequest(url: WebUri(widget.url)),
      initialSettings: InAppWebViewSettings(
        useShouldOverrideUrlLoading: true,
        mediaPlaybackRequiresUserGesture: false,
        allowsInlineMediaPlayback: true,
        iframeAllowFullscreen: true,
      ),
      onWebViewCreated: (controller) {
        _webViewController = controller;
      },
      onLoadStart: (controller, url) {
        setState(() {
          errorMessage = null;
        });
        _updateNavigationState();
      },
      onProgressChanged: (controller, newProgress) {
        setState(() {
          progress = newProgress / 100;
        });
        _updateNavigationState();
      },
      onLoadStop: (controller, url) async {
        await _updateNavigationState();
      },
      onReceivedError: (controller, request, error) {
        setState(() {
          errorMessage = error.description;
        });
        _updateNavigationState();
      },
    );
  }

  Widget _buildProgressIndicator(AppTheme theme) {
    if (progress >= 1.0) return const SizedBox.shrink();
    return AppSkeletonizer(
      enabled: true,
      child: LinearProgressIndicator(
        value: progress,
        backgroundColor: Colors.transparent,
        valueColor: AlwaysStoppedAnimation<Color>(
          theme.color.primary,
        ),
      ),
    );
  }

  Widget _buildNavigationBar(BuildContext context, AppTheme theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        boxShadow: theme.deco.cardShadow,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: Icon(
                Icons.arrow_back_ios,
                color: canGoBack ? null : theme.color.disabledText,
              ),
              onPressed: canGoBack
                  ? () async {
                      await _webViewController?.goBack();
                      await _updateNavigationState();
                    }
                  : null,
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () async {
                await _webViewController?.reload();
                await _updateNavigationState();
              },
            ),
            IconButton(
              icon: Icon(
                Icons.arrow_forward_ios,
                color: canGoForward ? null : theme.color.disabledText,
              ),
              onPressed: canGoForward
                  ? () async {
                      await _webViewController?.goForward();
                      await _updateNavigationState();
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(AppTheme theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '페이지를 불러오는 중 오류가 발생했습니다.\n$errorMessage',
              textAlign: TextAlign.center,
              style: theme.typo.body1.copyWith(color: Colors.red),
            ),
            SizedBox(height: theme.spacing.large),
            Button(
              text: '다시 시도',
              onPressed: () async {
                setState(() {
                  errorMessage = null;
                });
                await _webViewController?.reload();
                await _updateNavigationState();
              },
            ),
          ],
        ),
      ),
    );
  }
}
