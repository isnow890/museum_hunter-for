import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../base/app_card.dart';

class CommonCard extends ConsumerWidget {
  final Widget child;
  final Color? backgroundColor;
  final double? radius;
  final EdgeInsets? padding;
  final BoxBorder? border;
  final List<BoxShadow>? boxShadow;

  const CommonCard({
    required this.child,
    this.backgroundColor,
    this.radius,
    this.padding,
    this.border,
    this.boxShadow,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      type: AppCardType.primary,
      backgroundColor: backgroundColor,
      borderRadius: radius != null ? BorderRadius.circular(radius!) : null,
      padding: padding,
      border: border as Border?,
      boxShadow: boxShadow,
      child: child,
    );
  }
}
