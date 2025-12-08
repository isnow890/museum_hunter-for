import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/services/permission/permission_notifier_provider.dart';
import '../../../core/services/permission/permission_types.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/dialogs/custom_yes_no_dialog.dart';
import '../../../core/ui/feedback/feedback_widgets.dart';
import '../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../core/ui/widgets/permission_error_widget.dart';
import '../providers/book_cover_capture_provider.dart';
import '../providers/book_search_providers.dart';
import '../widgets/dialogs/ai_book_instruction_dialog.dart';
import 'book_search_live_screen.dart';

class BookCoverCaptureScreen extends ConsumerStatefulWidget {
  const BookCoverCaptureScreen({super.key});

  static const String routeName = 'book-cover-capture';

  @override
  ConsumerState<BookCoverCaptureScreen> createState() =>
      _BookCoverCaptureScreenState();
}

class _BookCoverCaptureScreenState
    extends ConsumerState<BookCoverCaptureScreen> {
  CameraController? _controller;
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCameraIfPermitted();

    // AI 책 분석 안내 다이얼로그 표시
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showAiBookInstructionDialog(context, ref);
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
    // bookCoverCaptureProvider는 autoDispose provider이므로
    // 화면을 떠나면 자동으로 dispose되고 타이머도 정리됩니다.
  }

  Future<void> _initializeCameraIfPermitted() async {
    // Check permission from Provider
    final permissions = ref.read(permissionNotifierProvider).valueOrNull;
    if (permissions?.camera == PermissionStatus.granted) {
      await _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        showToast('사용 가능한 카메라가 없습니다.');
        return;
      }

      _controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _controller!.initialize();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      showToast('카메라 초기화 실패: $e');
      // Refresh permission status in case of camera error
      ref.read(permissionNotifierProvider.notifier).refreshCameraPermission();
    }
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      showToast('카메라가 준비되지 않았습니다.');
      return;
    }

    try {
      final XFile image = await _controller!.takePicture();
      await ref
          .read(bookCoverCaptureProvider.notifier)
          .recognize(File(image.path));
    } catch (e) {
      if (mounted) {
        showToast('사진 촬영에 실패했습니다.');
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        await ref
            .read(bookCoverCaptureProvider.notifier)
            .recognize(File(image.path));
      }
    } catch (e) {
      if (mounted) {
        showToast('갤러리에서 이미지를 가져오는데 실패했습니다.');
      }
    }
  }

  void _handleCaptureStateChange(BookCoverCaptureState state) {
    if (!mounted) return;

    switch (state.status) {
      case BookCoverCaptureStatus.success:
        final query = state.searchQuery;
        if (query != null) {
          ref.read(bookSearchQueryProvider.notifier).update(query);
          context.goNamed(
            BookSearchLiveScreen.routeName,
            queryParameters: {'query': query},
          );
        }
        ref.read(bookCoverCaptureProvider.notifier).reset();
        break;
      case BookCoverCaptureStatus.failure:
        _showFailureDialog(state);
        ref.read(bookCoverCaptureProvider.notifier).reset();
        break;
      case BookCoverCaptureStatus.processing:
      case BookCoverCaptureStatus.idle:
        break;
    }
  }

  void _showFailureDialog(BookCoverCaptureState state) {
    switch (state.failureReason) {
      case BookCoverCaptureFailureReason.missingSearchQuery:
        _showErrorDialog(
          '책 정보를 찾을 수 없습니다',
          '표지에서 제목이나 ISBN을 찾을 수 없습니다.\n다른 각도에서 다시 촬영해주세요.',
        );
        return;
      case BookCoverCaptureFailureReason.recognitionFailed:
        _showErrorDialog(
          '책 인식 실패',
          '책 표지를 인식하지 못했습니다.\n조명이 밝은 곳에서 표지가 명확하게 보이도록\n다시 촬영해주세요.',
        );
        return;
      case BookCoverCaptureFailureReason.rateLimited:
        _showErrorDialog('AI 요청 한도 초과', '잠시 후 다시 시도해주세요.\n(약 1분 후 재시도 가능)');
        return;
      case BookCoverCaptureFailureReason.unknown:
      case BookCoverCaptureFailureReason.none:
        _showErrorDialog('오류 발생', '책 인식 중 오류가 발생했습니다.\n다시 시도해주세요.');
        return;
    }
  }

  void _showErrorDialog(String title, String message) {
    showCustomYesNoDialog(
      context: context,
      title: title,
      content: message,
      showNoButton: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);
    final captureState = ref.watch(bookCoverCaptureProvider);

    // 카메라 권한만 선택적으로 watch (select 사용으로 불필요한 rebuild 방지)
    final hasCameraPermission = ref.watch(
      permissionNotifierProvider.select(
        (state) => state.valueOrNull?.camera == PermissionStatus.granted,
      ),
    );

    // BookCoverCaptureState 상태 변경 감지
    ref.listen<BookCoverCaptureState>(bookCoverCaptureProvider, (
      previous,
      next,
    ) {
      if (previous?.status == next.status) {
        return;
      }
      _handleCaptureStateChange(next);
    });

    // 권한 변경 감지
    ref.listen<AsyncValue<AppPermissions>>(permissionNotifierProvider, (
      previous,
      next,
    ) {
      final previousCamera = previous?.valueOrNull?.camera;
      final nextCamera = next.valueOrNull?.camera;

      // 권한이 거부→승인으로 변경된 경우에만 처리
      if (previousCamera != PermissionStatus.granted &&
          nextCamera == PermissionStatus.granted) {
        _initializeCameraIfPermitted();
      }
    });

    return DefaultLayout.withTitle(
      title: '책 표지 촬영',
      canBack: true,
      layout: LayoutConfig(
        backgroundColor: theme.color.onSurface,
        resizeToAvoidBottomInset: false,
      ),
      child: !hasCameraPermission
          ? _buildPermissionErrorScreen()
          : captureState.isProcessing
          ? _buildLoadingScreen(captureState)
          : _buildCameraScreen(),
    );
  }

  Widget _buildPermissionErrorScreen() {
    return PermissionErrorWidget(
      permissionType: AppPermissionType.camera,
      customMessage: '카메라 권한이 필요합니다',
      customSubMessage: '책 표지 촬영을 위해 카메라 권한이 필요합니다.\n설정에서 카메라 권한을 허용해주세요.',
      onRetry: () async {
        // 권한이 허용된 후 카메라 초기화
        await _initializeCameraIfPermitted();
        // setState를 호출하여 UI를 업데이트하고 카메라 화면으로 전환
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  Widget _buildLoadingScreen(BookCoverCaptureState captureState) {
    final theme = ref.watch(themeServiceProvider);
    final progressPercent = (captureState.progress * 100).clamp(0, 100).toInt();
    final loadingMessage = captureState.loadingMessage ?? '책 정보를 정리하고 있어요';

    return Container(
      color: theme.color.onSurface,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Lottie 애니메이션
          Lottie.asset(
            'assets/animations/book_loader.json',
            width: 200,
            height: 200,
          ),
          SizedBox(height: theme.spacing.large),

          // 로딩 메시지
          Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.extraLarge),
            child: Text(
              loadingMessage,
              style: theme.typo.body1.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: theme.spacing.large),

          // 프로그레스 바
          Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.extraLarge),
            child: Column(
              children: [
                AppSkeletonizer(
                  enabled: true,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: theme.color.hintBackground,
                      borderRadius: theme.shape.md,
                    ),
                    child: LinearProgressIndicator(
                      value: captureState.progress,
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.color.primary,
                      ),
                      minHeight: 8,
                    ),
                  ),
                ),
                SizedBox(height: theme.spacing.small),
                Text(
                  '$progressPercent%',
                  style: theme.typo.body2.copyWith(
                    color: theme.color.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraScreen() {
    final theme = ref.watch(themeServiceProvider);

    if (_controller == null || !_isCameraInitialized) {
      return const AppLoadingIndicator(type: AppLoadingType.circular);
    }

    return Stack(
      children: [
        // 카메라 프리뷰
        Positioned.fill(child: CameraPreview(_controller!)),

        // 안내 텍스트
        Positioned(
          top: theme.spacing.extraLarge,
          left: theme.spacing.large,
          right: theme.spacing.large,
          child: Container(
            padding: EdgeInsets.all(theme.spacing.medium),
            decoration: BoxDecoration(
              color: theme.color.accentBlack.withValues(alpha: 0.7),
              borderRadius: theme.shape.md,
            ),
            child: Text(
              '책 표지를 화면 중앙에 맞춰주세요',
              style: theme.typo.body1.copyWith(
                color: theme.color.onPrimary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),

        // 하단 버튼들
        Positioned(
          bottom: theme.spacing.extraLarge,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // 갤러리 버튼
              _buildActionButton(
                icon: Icons.photo_library,
                label: '갤러리',
                onTap: _pickFromGallery,
              ),

              // 촬영 버튼 (크게)
              _buildCaptureButton(),

              // 플래시 버튼
              _buildActionButton(
                icon: _controller!.value.flashMode == FlashMode.torch
                    ? Icons.flash_on
                    : Icons.flash_off,
                label: '플래시',
                onTap: () async {
                  if (_controller!.value.flashMode == FlashMode.torch) {
                    await _controller!.setFlashMode(FlashMode.off);
                  } else {
                    await _controller!.setFlashMode(FlashMode.torch);
                  }
                  setState(() {});
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final theme = ref.watch(themeServiceProvider);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: theme.color.accentBlack.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: theme.color.onPrimary, size: 28),
          ),
          SizedBox(height: theme.spacing.small),
          Text(
            label,
            style: theme.typo.body2.copyWith(
              color: theme.color.onPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptureButton() {
    final theme = ref.watch(themeServiceProvider);

    return GestureDetector(
      onTap: _takePicture,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: theme.color.primary,
          shape: BoxShape.circle,
          border: Border.all(color: theme.color.onPrimary, width: 4),
        ),
        child: Icon(Icons.camera_alt, color: theme.color.onPrimary, size: 36),
      ),
    );
  }
}
