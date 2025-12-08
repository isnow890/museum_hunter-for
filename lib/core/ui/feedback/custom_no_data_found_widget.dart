import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';

class CustomNoDataFoundWidget extends ConsumerWidget {
  final String title;
  const CustomNoDataFoundWidget({super.key, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: theme.typo.subtitle1.copyWith(color: theme.color.disabledText),
          ),
        ],
      ),
    );
  }
}
