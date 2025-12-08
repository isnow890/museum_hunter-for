import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/foundation/app_theme.dart';
import '../../theme/theme_provider.dart';
import '../buttons/common/button.dart';
import '../../../gen/assets.gen.dart';

/// 빈 상태를 일관되게 표시하는 공용 컴포넌트
///
/// 아이콘, 일러스트 이미지, 제목, 설명, CTA 버튼을 유연하게 조합할 수 있습니다.
///
/// 예시:
/// ```dart
/// EmptyStateCard(
///   icon: Icons.favorite_border,
///   title: '즐겨찾기한 장소가 없어요',
///   subtitle: '관심있는 장소를 즐겨찾기에 추가해보세요',
/// )
///
/// EmptyStateCard(
///   imagePath: 'assets/images/states/not_found.png',
///   title: '등록된 자녀가 없습니다',
///   subtitle: '자녀 정보를 등록하면 맞축형 추천을 받을 수 있어요',
///   actionButton: Button(
///     text: '자녀 추가하기',
///     onPressed: () => context.pushNamed('child_profile_input'),
///   ),
/// )
/// ```
class EmptyStateCard extends ConsumerWidget {
  /// 아이콘 (IconData)
  final IconData? icon;

  /// SVG 아이콘 경로
  final String? svgIconPath;

  /// 일러스트 이미지 경로 (asset)
  final String? imagePath;

  /// 제목
  final String title;

  /// 부제목/설명
  final String? subtitle;

  /// CTA 버튼
  final Widget? actionButton;

  /// 아이콘 크기
  final double iconSize;

  /// 이미지 크기
  final double imageSize;

  /// 커스텀 위젯 (기본 구조를 대체할 때 사용)
  final Widget? customWidget;

  const EmptyStateCard({
    super.key,
    this.icon,
    this.svgIconPath,
    this.imagePath,
    required this.title,
    this.subtitle,
    this.actionButton,
    this.iconSize = 64.0,
    this.imageSize = 70.0,
    this.customWidget,
  }) : assert(
         icon != null ||
             svgIconPath != null ||
             imagePath != null ||
             customWidget != null,
         'icon, svgIconPath, imagePath, 또는 customWidget 중 하나는 필수입니다.',
       );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appTheme = ref.watch(themeServiceProvider);

    if (customWidget != null) {
      return customWidget!;
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.all(appTheme.spacing.large),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 아이콘 또는 이미지
            _buildVisual(appTheme),
            SizedBox(height: appTheme.spacing.medium),

            // 제목
            Text(
              title,
              style: appTheme.typo.headline6.copyWith(
                color: appTheme.color.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),

            // 부제목
            if (subtitle != null) ...[
              SizedBox(height: appTheme.spacing.small),
              Text(
                subtitle!,
                style: appTheme.typo.body2.copyWith(
                  color: appTheme.color.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],

            // CTA 버튼
            if (actionButton != null) ...[
              SizedBox(height: appTheme.spacing.large),
              actionButton!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVisual(AppTheme appTheme) {
    if (imagePath != null) {
      return Image.asset(
        imagePath!,
        width: imageSize,
        height: imageSize,
        fit: BoxFit.contain,
      );
    }

    if (icon != null) {
      return Icon(icon!, size: iconSize, color: appTheme.color.textSecondary);
    }

    if (svgIconPath != null) {
      return SvgPicture.asset(
        svgIconPath!,
        width: iconSize,
        height: iconSize,
        colorFilter: ColorFilter.mode(
          appTheme.color.textSecondary,
          BlendMode.srcIn,
        ),
      );
    }

    // 기본 아이콘
    return Icon(
      Icons.inbox_outlined,
      size: iconSize,
      color: appTheme.color.textSecondary,
    );
  }
}

/// 자주 사용하는 EmptyStateCard 조합들
class EmptyStateCards {
  /// 즐겨찾기 빈 상태
  static Widget favorites({VoidCallback? onAction}) {
    return const EmptyStateCard(
      icon: Icons.favorite_border,
      title: '즐겨찾기한 장소가 없어요',
      subtitle: '관심있는 장소를 즐겨찾기에 추가해보세요',
    );
  }

  /// 방문 기록 빈 상태
  static Widget visited({VoidCallback? onAction}) {
    return const EmptyStateCard(
      icon: Icons.location_on_outlined,
      title: '아직 방문한 장소가 없어요',
      subtitle: '여러 장소를 방문하고 기록을 남겨보세요',
    );
  }

  /// 자녀 프로필 빈 상태
  static Widget childProfile({required VoidCallback onAddChild}) {
    return EmptyStateCard(
      imagePath: Assets.images.states.notFound.path,
      title: '등록된 자녀가 없습니다',
      subtitle: '자녀 정보를 등록하면 맞축형 추천을 받을 수 있어요',
      actionButton: Button(
        size: ButtonSize.small,
        text: '자녀 등록하기',
        onPressed: onAddChild,
      ),
    );
  }

  /// 기본 데이터 없음 상태
  static Widget noData({String? message}) {
    return EmptyStateCard(
      icon: Icons.inbox_outlined,
      title: message ?? '데이터가 없습니다',
    );
  }
}
