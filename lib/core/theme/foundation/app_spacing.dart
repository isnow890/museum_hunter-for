import 'package:flutter/material.dart';

@immutable
class AppSpacing {
  const AppSpacing({
    required this.extraSmall,
    required this.small,
    required this.medium,
    required this.large,
    required this.extraLarge,
  });

  final double extraSmall;
  final double small;
  final double medium;
  final double large;
  final double extraLarge;
  
  // xSmall은 extraSmall과 동일하게 매핑
  double get xSmall => extraSmall;
}
