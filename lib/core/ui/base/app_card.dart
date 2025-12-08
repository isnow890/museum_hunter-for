import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';
import '../../theme/foundation/app_theme.dart';

/// 앱 전체에서 사용하는 통합 카드 위젯
///
/// 사용 예시:
/// ```dart
/// AppCard(
///   type: AppCardType.elevated,
///   onTap: () => print('카드 탭됨'),
///   child: Text('카드 내용'),
/// )
/// ```
class AppCard extends ConsumerWidget {
  final Widget child;
  final AppCardType type;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final List<BoxShadow>? boxShadow;
  final Border? border;

  const AppCard({
    Key? key,
    required this.child,
    this.type = AppCardType.primary,
    this.padding,
    this.margin,
    this.onTap,
    this.width,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.boxShadow,
    this.border,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    // 타입별 기본 스타일 설정
    final cardStyle = _getCardStyle(theme, type);

    final decoration = BoxDecoration(
      color: backgroundColor ?? cardStyle.backgroundColor,
      borderRadius: borderRadius ?? cardStyle.borderRadius,
      boxShadow: boxShadow ?? cardStyle.boxShadow,
      border: border ?? cardStyle.border,
    );

    Widget cardWidget = Container(
      width: width,
      height: height,
  margin: margin,
      padding: padding ?? cardStyle.defaultPadding,
      decoration: decoration,
      child: child,
    );

    if (onTap != null) {
      cardWidget = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius ?? cardStyle.borderRadius,
          child: cardWidget,
        ),
      );
    }

    return cardWidget;
  }

  _CardStyle _getCardStyle(AppTheme theme, AppCardType type) {
    switch (type) {
      case AppCardType.primary:
        return _CardStyle(
          backgroundColor: theme.color.onSurface,
          borderRadius: theme.shape.lg,
          boxShadow: theme.deco.cardShadow,
          defaultPadding: EdgeInsets.all(theme.spacing.medium),
        );

      case AppCardType.secondary:
        return _CardStyle(
          backgroundColor: theme.color.surface,
          borderRadius: theme.shape.md,
          boxShadow: [],
          border: Border.all(
            color: theme.color.borderColor.withValues(alpha: 0.2),
            width: 1,
          ),
          defaultPadding: EdgeInsets.all(theme.spacing.medium),
        );

      case AppCardType.elevated:
        return _CardStyle(
          backgroundColor: theme.color.onSurface,
          borderRadius: theme.shape.lg,
          boxShadow: theme.deco.elevatedShadow,
          defaultPadding: EdgeInsets.all(theme.spacing.medium),
        );

      case AppCardType.flat:
        return _CardStyle(
          backgroundColor: Colors.transparent,
          borderRadius: theme.shape.md,
          boxShadow: [],
          defaultPadding: EdgeInsets.all(theme.spacing.small),
        );

      case AppCardType.outlined:
        return _CardStyle(
          backgroundColor: Colors.transparent,
          borderRadius: theme.shape.md,
          boxShadow: [],
          border: Border.all(color: theme.color.borderColor, width: 1),
          defaultPadding: EdgeInsets.all(theme.spacing.medium),
        );
    }
  }
}

/// 카드 타입 열거형
enum AppCardType {
  /// 기본 카드 (배경색 + 그림자)
  primary,

  /// 보조 카드 (연한 배경 + 테두리)
  secondary,

  /// 강조 카드 (진한 그림자)
  elevated,

  /// 평면 카드 (배경 투명)
  flat,

  /// 테두리 카드 (배경 투명 + 테두리)
  outlined,
}

/// 카드 스타일 데이터 클래스
class _CardStyle {
  final Color backgroundColor;
  final BorderRadius borderRadius;
  final List<BoxShadow> boxShadow;
  final Border? border;
  final EdgeInsetsGeometry defaultPadding;

  const _CardStyle({
    required this.backgroundColor,
    required this.borderRadius,
    required this.boxShadow,
    required this.defaultPadding,
    this.border,
  });
}

/// 특정 용도별 카드 위젯들

/// 박물관/장소 카드용 위젯
class PlaceCard extends ConsumerWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  const PlaceCard({Key? key, required this.child, this.onTap, this.padding})
    : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return AppCard(
      type: AppCardType.primary,
      onTap: onTap,
      padding: padding ?? EdgeInsets.symmetric(
        horizontal: theme.spacing.large,
        vertical: theme.spacing.medium,
      ),
      child: child,
    );
  }
}

/// 정보 표시용 카드 위젯
class InfoCard extends ConsumerWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  const InfoCard({Key? key, required this.child, this.onTap, this.padding})
    : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      type: AppCardType.secondary,
      onTap: onTap,
      padding: padding,
      child: child,
    );
  }
}

/// 스켈레톤용 카드 위젯
class SkeletonCard extends ConsumerWidget {
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;

  const SkeletonCard({Key? key, this.width, this.height, this.margin})
    : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return AppCard(
      type: AppCardType.flat,
      width: width,
      height: height,
      margin: margin,
      backgroundColor: theme.color.disabledBackground,
      child: const SizedBox.shrink(),
    );
  }
}
