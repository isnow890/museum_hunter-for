import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../base/app_card.dart';
import '../../theme/theme_provider.dart';

/// 공통 Pill 스타일 위젯 (AppCard 기반)
class CommonPill extends ConsumerWidget {
  final Widget child;
  final Color? backgroundColor;
  final double? radius;
  final EdgeInsets? padding;
  final BoxBorder? border;

  const CommonPill({
    required this.child,
    this.backgroundColor,
    this.radius,
    this.padding,
    this.border,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      type: AppCardType.flat,
      backgroundColor: backgroundColor ?? ref.read(themeServiceProvider).color.hintBackground,
      borderRadius: radius != null ? BorderRadius.circular(radius!) : BorderRadius.circular(16),
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      border: border as Border?,
      child: child,
    );
  }
}
