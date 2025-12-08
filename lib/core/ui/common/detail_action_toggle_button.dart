import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/theme_provider.dart';
import '../../../gen/assets.gen.dart';

/// 상세 화면의 즐겨찾기/방문 토글 버튼을 위한 공용 컴포넌트
///
/// 아이콘, 활성/비활성 색상, 상태 업데이트 콜백, 토스트 메시지를 유연하게 설정할 수 있습니다.
///
/// 예시:
/// ```dart
/// DetailActionToggleButton(
///   iconPath: Assets.icons.features.bookmark.path,
///   activeIconPath: Assets.icons.features.bookmarkFilled.path,
///   isActive: isFavorite,
///   activeColor: theme.color.star,
///   inactiveColor: theme.color.textSecondary,
///   size: 20,
///   onPressed: () async {
///     await toggleFavorite();
///     showToastMessage(context, '즐겨찾기에 추가되었습니다');
///   },
///   successMessage: '즐겨찾기에 추가되었습니다',
///   removeMessage: '즐겨찾기에서 제거되었습니다',
/// )
/// ```
class DetailActionToggleButton extends ConsumerWidget {
  /// 비활성 상태 아이콘 경로 (SVG)
  final String iconPath;

  /// 활성 상태 아이콘 경로 (SVG)
  final String activeIconPath;

  /// 현재 활성 상태
  final bool isActive;

  /// 활성 상태 색상
  final Color activeColor;

  /// 비활성 상태 색상
  final Color inactiveColor;

  /// 아이콘 크기
  final double size;

  /// 버튼 클릭 콜백
  final VoidCallback onPressed;

  /// 성공 메시지 (활성화 시)
  final String? successMessage;

  /// 제거 메시지 (비활성화 시)
  final String? removeMessage;

  /// 에러 메시지
  final String? errorMessage;

  /// 버튼 패딩
  final EdgeInsets? padding;

  const DetailActionToggleButton({
    super.key,
    required this.iconPath,
    required this.activeIconPath,
    required this.isActive,
    required this.activeColor,
    required this.inactiveColor,
    this.size = 20.0,
    required this.onPressed,
    this.successMessage,
    this.removeMessage,
    this.errorMessage,
    this.padding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: theme.shape.xxl,
        onTap: onPressed,
        child: Padding(
          padding: padding ?? EdgeInsets.all(theme.spacing.small),
          child: SvgPicture.asset(
            isActive ? activeIconPath : iconPath,
            width: size,
            height: size,
            colorFilter: ColorFilter.mode(
              isActive ? activeColor : inactiveColor,
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}

/// IconButton 형태의 DetailActionToggleButton
class DetailActionIconButton extends ConsumerWidget {
  /// 비활성 상태 아이콘 경로 (SVG)
  final String iconPath;

  /// 활성 상태 아이콘 경로 (SVG)
  final String activeIconPath;

  /// 현재 활성 상태
  final bool isActive;

  /// 활성 상태 색상
  final Color activeColor;

  /// 비활성 상태 색상
  final Color inactiveColor;

  /// 아이콘 크기
  final double size;

  /// 버튼 클릭 콜백
  final VoidCallback onPressed;

  const DetailActionIconButton({
    super.key,
    required this.iconPath,
    required this.activeIconPath,
    required this.isActive,
    required this.activeColor,
    required this.inactiveColor,
    this.size = 24.0,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      onPressed: onPressed,
      icon: SvgPicture.asset(
        isActive ? activeIconPath : iconPath,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(
          isActive ? activeColor : inactiveColor,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

/// 자주 사용하는 DetailActionToggleButton 조합들
class DetailActionButtons {
  /// 즐겨찾기 토글 버튼 (소형)
  static Widget favoriteToggle({
    required bool isActive,
    required VoidCallback onPressed,
    double size = 20.0,
    String? successMessage,
    String? removeMessage,
  }) {
    return Consumer(
      builder: (context, ref, child) {
        final theme = ref.watch(themeServiceProvider);

        return DetailActionToggleButton(
          iconPath: Assets.icons.features.bookmark.path,
          activeIconPath: Assets.icons.features.bookmarkFilled.path,
          isActive: isActive,
          activeColor: theme.color.star,
          inactiveColor: theme.color.textSecondary,
          size: size,
          onPressed: onPressed,
          successMessage: successMessage ?? '즐겨찾기에 추가되었습니다.',
          removeMessage: removeMessage ?? '즐겨찾기에서 해제되었습니다.',
          errorMessage: '즐겨찾기 처리 중 오류가 발생했습니다.',
        );
      },
    );
  }

  /// 방문 토글 버튼 (소형)
  static Widget visitedToggle({
    required bool isActive,
    required VoidCallback onPressed,
    double size = 20.0,
    String? successMessage,
    String? removeMessage,
  }) {
    return Consumer(
      builder: (context, ref, child) {
        final theme = ref.watch(themeServiceProvider);

        return DetailActionToggleButton(
          iconPath: Assets.icons.features.visited.path,
          activeIconPath: Assets.icons.features.visitedFilled.path,
          isActive: isActive,
          activeColor: Colors.red,
          inactiveColor: theme.color.textSecondary,
          size: size,
          onPressed: onPressed,
          successMessage: successMessage ?? '가본곳에 추가되었습니다.',
          removeMessage: removeMessage ?? '가본곳에서 해제되었습니다.',
          errorMessage: '방문 기록 처리 중 오류가 발생했습니다.',
        );
      },
    );
  }

  /// 즐겨찾기 토글 버튼 (IconButton)
  static Widget favoriteIconButton({
    required bool isActive,
    required VoidCallback onPressed,
    double size = 24.0,
  }) {
    return Consumer(
      builder: (context, ref, child) {
        final theme = ref.watch(themeServiceProvider);

        return DetailActionIconButton(
          iconPath: Assets.icons.features.bookmark.path,
          activeIconPath: Assets.icons.features.bookmarkFilled.path,
          isActive: isActive,
          activeColor: theme.color.star,
          inactiveColor: theme.color.textSecondary,
          size: size,
          onPressed: onPressed,
        );
      },
    );
  }

  /// 방문 토글 버튼 (IconButton)
  static Widget visitedIconButton({
    required bool isActive,
    required VoidCallback onPressed,
    double size = 24.0,
  }) {
    return Consumer(
      builder: (context, ref, child) {
        final theme = ref.watch(themeServiceProvider);

        return DetailActionIconButton(
          iconPath: Assets.icons.features.visited.path,
          activeIconPath: Assets.icons.features.visitedFilled.path,
          isActive: isActive,
          activeColor: Colors.red,
          inactiveColor: theme.color.textSecondary,
          size: size,
          onPressed: onPressed,
        );
      },
    );
  }
}
