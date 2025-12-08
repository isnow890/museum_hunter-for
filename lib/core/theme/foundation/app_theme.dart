import 'package:flutter/material.dart';

import '../res/typo.dart';
import 'app_spacing.dart';
import 'app_shape.dart';

part 'app_color.dart';
part 'app_deco.dart';
part 'app_typo.dart';

abstract class AppTheme {
  late final Brightness brightness;
  late final AppColor color;
  late final AppDeco deco;
  late final AppTypo typo;
  late final AppSpacing spacing;
  late final AppShape shape;
  
  // Material Design TextTheme 호환을 위한 abstract getter
  TextTheme get textTheme;
}
