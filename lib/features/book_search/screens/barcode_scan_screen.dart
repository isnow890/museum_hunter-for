import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/services/permission/permission_notifier_provider.dart';
import '../../../core/services/permission/permission_types.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/widgets/permission_error_widget.dart';
import '../providers/book_search_providers.dart';
import '../widgets/dialogs/barcode_instruction_dialog.dart';
import 'book_search_live_screen.dart';

class BarcodeScanScreen extends ConsumerStatefulWidget {
  const BarcodeScanScreen({super.key});

  static const String routeName = 'barcode-scan';

  @override
  ConsumerState<BarcodeScanScreen> createState() => _BarcodeScanScreenState();
}

class _BarcodeScanScreenState extends ConsumerState<BarcodeScanScreen>
    with TickerProviderStateMixin {
  MobileScannerController? controller;
  bool isDetected = false;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _initializeScannerIfPermitted();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat(reverse: true);

    // 바코드 스캔 안내 다이얼로그 표시
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showBarcodeInstructionDialog(context, ref);
      }
    });

    // 권한 변경 감지는 build 메서드 내에서 처리
  }

  Future<void> _initializeScannerIfPermitted() async {
    // Check permission from Provider
    final permissions = ref.read(permissionNotifierProvider).valueOrNull;
    if (permissions?.camera == PermissionStatus.granted) {
      controller = MobileScannerController();
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    // 카메라 권한만 선택적으로 watch (select 사용으로 불필요한 rebuild 방지)
    final hasCameraPermission = ref.watch(
      permissionNotifierProvider.select(
        (state) => state.valueOrNull?.camera == PermissionStatus.granted,
      ),
    );

    // 권한 변경 감지 (build 메서드 내에서 처리)
    ref.listen<AsyncValue<AppPermissions>>(permissionNotifierProvider, (
      previous,
      next,
    ) {
      final previousCamera = previous?.valueOrNull?.camera;
      final nextCamera = next.valueOrNull?.camera;

      // 권한이 거부→승인으로 변경된 경우에만 처리
      if (previousCamera != PermissionStatus.granted &&
          nextCamera == PermissionStatus.granted) {
        _initializeScannerIfPermitted();
      }
    });

    return DefaultLayout.withTitle(
      title: 'ISBN 스캔',
      canBack: true,
      layout: LayoutConfig(
        backgroundColor: theme.color.onSurface,
        resizeToAvoidBottomInset: true,
      ),
      actions: [
        if (hasCameraPermission && controller != null)
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => controller!.toggleTorch(),
          ),
      ],
      child: !hasCameraPermission
          ? _buildPermissionErrorScreen()
          : _buildScannerScreen(),
    );
  }

  Widget _buildPermissionErrorScreen() {
    return PermissionErrorWidget(
      permissionType: AppPermissionType.camera,
      customMessage: '카메라 권한이 필요합니다',
      customSubMessage: 'ISBN 바코드 스캔을 위해 카메라 권한이 필요합니다.\n설정에서 카메라 권한을 허용해주세요.',
      onRetry: () async {
        // 권한이 허용된 후 스캐너 초기화
        await _initializeScannerIfPermitted();
        // setState를 호출하여 UI를 업데이트하고 스캐너 화면으로 전환
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  Widget _buildScannerScreen() {
    final theme = ref.watch(themeServiceProvider);

    if (controller == null) {
      return const AppLoadingIndicator(
        type: AppLoadingType.circular,
      );
    }

    return Stack(
      children: [
        // 카메라 스캐너
        MobileScanner(
          controller: controller!,
          onDetect: (capture) async {
            if (!isDetected) {
              isDetected = true;
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                final String? code = barcode.rawValue;
                if (code != null) {
                  if (RegExp(r'^\d{13}$').hasMatch(code)) {
                    await HapticFeedback.mediumImpact();
                    if (mounted) {
                      ref.read(bookSearchQueryProvider.notifier).update(code);
                      context.goNamed(
                        BookSearchLiveScreen.routeName,
                        queryParameters: {'query': code},
                      );
                    }
                  } else {
                    showToast('유효하지 않은 ISBN입니다.');
                    isDetected = false;
                  }
                  break;
                }
              }
            }
          },
          errorBuilder: (context, error) {
            // 카메라 에러 발생 시 Provider에서 권한 상태를 다시 확인
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                ref
                    .read(permissionNotifierProvider.notifier)
                    .refreshCameraPermission();
              }
            });
            return const SizedBox.shrink();
          },
        ),
        // 스캔 영역 외부 어둡게 처리
        Container(
          child: Column(
            children: [
              // 위쪽 어두운 영역
              Expanded(flex: 1, child: Container(color: theme.color.textPrimary)),
              // 중간 스캔 영역 (투명)
              Row(
                children: [
                  // 왼쪽 어두운 영역
                  Expanded(
                    flex: 1,
                    child: Container(height: 250, color: theme.color.textPrimary),
                  ),
                  // 스캔 영역 (투명)
                  Container(width: 250, height: 250, color: Colors.transparent),
                  // 오른쪽 어두운 영역
                  Expanded(
                    flex: 1,
                    child: Container(height: 250, color: theme.color.textPrimary),
                  ),
                ],
              ),
              // 아래쪽 어두운 영역
              Expanded(flex: 1, child: Container(color: theme.color.textPrimary)),
            ],
          ),
        ),
        // 스캔 영역 테두리
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: theme.color.primary, width: 2),
              color: Colors.transparent,
            ),
          ),
        ),
        // 스캔 라인 애니메이션
        Center(
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return SizedBox(
                width: 250,
                height: 250,
                child: Stack(
                  children: [
                    Positioned(
                      left: 10,
                      right: 10,
                      top: 10 + (230 * _animation.value),
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withValues(alpha: 0.6),
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        // 안내 텍스트 (스캔 영역 바로 위)
        Positioned(
          // 스캔 영역(250x250)이 화면 중앙에 있으므로, 그 위에 32+8(px)만큼 띄움
          bottom: MediaQuery.of(context).size.height / 2 + 140,
          left: theme.spacing.large,
          right: theme.spacing.large,
          child: Column(
            children: [
              Icon(
                Icons.qr_code_scanner,
                color: theme.color.onPrimary,
                size: 32,
              ),
              SizedBox(height: theme.spacing.small),
              Text(
                '책 뒷면 하단의 ISBN13 바코드를 스캔해주세요',
                style: theme.typo.body1.copyWith(
                  color: theme.color.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: theme.spacing.xSmall),
              Text(
                '보통 책의 뒷표지 하단에 13자리 숫자로 된 바코드가 있습니다',
                style: theme.typo.body2.copyWith(
                  color: theme.color.onPrimary.withValues(alpha: 0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        // 하단 안내 메시지 (스캔 영역 바로 아래)
        Positioned(
          top: MediaQuery.of(context).size.height / 2 + 100 + 32,
          left: theme.spacing.large,
          right: theme.spacing.large,
          child: Container(
            padding: EdgeInsets.all(theme.spacing.medium),
            decoration: BoxDecoration(
              color: theme.color.textPrimary,
              borderRadius: theme.shape.md,
            ),
            child: Text(
              'ISBN 바코드를 스캔하여 책 정보를 검색합니다.',
              style: theme.typo.body2.copyWith(color: theme.color.onPrimary),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
