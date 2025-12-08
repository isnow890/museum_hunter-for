import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';

class CustomBaseMenuCard extends ConsumerStatefulWidget {
  const CustomBaseMenuCard({
    this.onPressed,
    required this.title,
    required this.rightWidget,
    super.key,
  });
  final String title;
  final Widget rightWidget;
  final GestureTapCallback? onPressed;

  @override
  _CustomBaseMenuCardState createState() => _CustomBaseMenuCardState();
}

class _CustomBaseMenuCardState extends ConsumerState<CustomBaseMenuCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onPressed,
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 100),
                style: theme.typo.subtitle1.copyWith(
                  color: _isPressed
                      ? theme.color.disabledText
                      : theme.color.textPrimary,
                ),
                child: Text(widget.title),
              ),
              widget.rightWidget,
            ],
          ),
        ),
      ),
    );
  }
}
