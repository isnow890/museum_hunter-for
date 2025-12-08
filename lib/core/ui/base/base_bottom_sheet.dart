import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';
import '../../theme/foundation/app_theme.dart';

class BaseBottomSheet extends ConsumerWidget {
  const BaseBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.titleAction,
    this.padding,
    this.isRoundAll,
    this.constraints,
    this.showCloseButton = false,
    this.isDraggable = false,
    this.initialChildSize = 0.5,
    this.minChildSize = 0.25,
    this.maxChildSize = 0.9,
    this.onClose,
  });

  final Widget child;
  final String? title;
  final Widget? titleAction;
  final EdgeInsets? padding;
  final bool? isRoundAll;
  final BoxConstraints? constraints;
  final bool showCloseButton;
  final bool isDraggable;
  final double initialChildSize;
  final double minChildSize;
  final double maxChildSize;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    if (isDraggable) {
      return DraggableScrollableSheet(
        initialChildSize: initialChildSize,
        minChildSize: minChildSize,
        maxChildSize: maxChildSize,
        expand: false,
        builder: (context, scrollController) {
          return SafeArea(
            top: false,
            child: _buildContent(context, theme, scrollController),
          );
        },
      );
    }

    return _buildContent(context, theme, null);
  }

  Widget _buildContent(
    BuildContext context,
    AppTheme theme,
    ScrollController? scrollController,
  ) {
    final defaultConstraints = BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.9,
      minHeight: MediaQuery.of(context).size.height * 0.2,
    );

    return Container(
      constraints: constraints ?? defaultConstraints,
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        borderRadius: isRoundAll ?? false
            ? theme.shape.md
            : BorderRadius.only(
                topLeft: theme.shape.md.topLeft,
                topRight: theme.shape.md.topRight,
              ),
        boxShadow: const [],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 드래그 핸들 (항상 표시)
          Container(
            margin: const EdgeInsets.only(top: 8, bottom: 8),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: theme.color.disabledBackground,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // 헤더 (타이틀과 닫기 버튼)
          if (title != null || showCloseButton || titleAction != null) ...[
            Container(
              padding: EdgeInsets.fromLTRB(
                theme.spacing.large,
                theme.spacing.small,
                theme.spacing.large,
                theme.spacing.small,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (title != null)
                    Expanded(
                      child: Text(
                        title!,
                        style: theme.typo.headline3.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  if (titleAction != null) titleAction!,
                  if (showCloseButton)
                    IconButton(
                      onPressed: onClose ?? () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: theme.color.textSecondary),
                      splashRadius: 20,
                    ),
                ],
              ),
            ),
          ],

          // 컨텐츠
          Flexible(
            child: Container(
              padding:
                  padding ??
                  EdgeInsets.symmetric(
                    horizontal: theme.spacing.large,
                    vertical: theme.spacing.medium,
                  ),
              child: scrollController != null
                  ? SingleChildScrollView(
                      controller: scrollController,
                      child: child,
                    )
                  : child,
            ),
          ),
        ],
      ),
    );
  }
}
