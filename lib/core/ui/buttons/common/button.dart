import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/theme_provider.dart';
import '../../../theme/foundation/app_theme.dart';
import '../../../theme/foundation/app_animation.dart';
import '../../images/asset_icon.dart';
import '../../feedback/app_loading_indicator.dart';
import 'icon_data.dart';

part 'button_size.dart';
part 'button_type.dart';

class Button extends ConsumerStatefulWidget {
  const Button({
    this.widget,
    this.pngPath,
    this.iconData,
    super.key,
    required this.onPressed,
    this.text,
    this.icon,
    this.color,
    this.backgroundColor,
    this.borderColor,
    this.width,
    this.isLoading = false,
    ButtonType? type,
    ButtonSize? size,
    bool? isInactive,
  }) : type = type ?? ButtonType.fill,
       size = size ?? ButtonSize.medium,
       isInactive = isInactive ?? isLoading;

  /// 클릭 이벤트
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Button 타입 & 크기
  final ButtonType type;
  final ButtonSize size;

  /// 비활성화 여부
  final bool isInactive;

  /// 텍스트 & 아이콘
  final String? text;
  final String? icon;

  /// 폭
  final double? width;

  /// 커스텀 색상
  final Color? color;
  final Color? backgroundColor;
  final Color? borderColor;

  final IconData? iconData;

  final String? pngPath;
  final Widget? widget;

  @override
  ConsumerState<Button> createState() => _ButtonState();
}

class _ButtonState extends ConsumerState<Button> {
  /// 버튼이 눌려있는지 여부
  bool isPressed = false;

  /// 비활성화 여부
  bool get isInactive => isPressed || widget.isInactive;

  /// Text & Icon Color
  Color get color =>
      widget.type.getColor(context, ref, isInactive, widget.color);

  /// Background Color
  Color get backgroundColor => widget.type.getBackgroundColor(
    context,
    ref,
    isInactive,
    widget.backgroundColor,
  );

  /// Border
  Border? get border {
    // borderColor가 명시적으로 지정된 경우 테두리 표시
    if (widget.borderColor != null) {
      return Border.all(color: widget.borderColor!);
    }
    // 그렇지 않으면 ButtonType의 기본 동작 사용
    return widget.type.getBorder(context, ref, isInactive, widget.borderColor);
  }

  /// 버튼 클릭 이벤트
  void onPressed(bool newIsPressed) {
    if (isPressed == newIsPressed) return;
    setState(() {
      isPressed = newIsPressed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return GestureDetector(
      onTapUp: (details) {
        onPressed(false);
        if (!isInactive && !widget.isLoading) {
          widget.onPressed!();
        }
      },
      onTapDown: (details) => onPressed(true),
      onTapCancel: () => onPressed(false),
      child: AnimatedContainer(
        duration: AppAnimation.ultraFast,
        curve: AppAnimation.fastCurve,
        width: widget.width,
        constraints: BoxConstraints(minHeight: widget.size.minHeight),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: theme.shape.md,
          border: border,
        ),
        padding: EdgeInsets.all(widget.size.padding),
        child: _buildButtonContent(theme),
      ),
    );
  }

  Widget _buildButtonContent(AppTheme theme) {
    return Row(
      mainAxisSize: widget.width != null ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ..._buildLoadingIndicator(theme),
        ..._buildPngIcon(theme),
        ..._buildAssetIcon(theme),
        ..._buildIconData(theme),
        ..._buildCustomWidget(theme),
        _buildText(theme),
      ],
    );
  }

  List<Widget> _buildLoadingIndicator(AppTheme theme) {
    if (!widget.isLoading) return [];
    return [
      const SizedBox(
        width: 20,
        height: 20,
        child: AppLoadingIndicator(
          type: AppLoadingType.circularSmall,
          size: 20,
          strokeWidth: 2,
          center: false,
        ),
      ),
      if (widget.text != null) SizedBox(width: theme.spacing.small),
    ];
  }

  List<Widget> _buildPngIcon(AppTheme theme) {
    if (widget.pngPath == null) return [];
    return [
      Image.asset(widget.pngPath!, width: 24, height: 24),
      if (widget.text != null && !widget.isLoading)
        SizedBox(width: theme.spacing.small),
    ];
  }

  List<Widget> _buildAssetIcon(AppTheme theme) {
    if (widget.icon == null || widget.isLoading) return [];
    return [
      AssetIcon(widget.icon!, color: color),
      if (widget.text != null) SizedBox(width: theme.spacing.small),
    ];
  }

  List<Widget> _buildIconData(AppTheme theme) {
    if (widget.iconData == null || widget.isLoading) return [];
    return [
      IconDataGet(
        size: widget.size == ButtonSize.small ? 17 : null,
        widget.iconData!,
        color: color,
      ),
      if (widget.text != null) SizedBox(width: theme.spacing.small),
    ];
  }

  List<Widget> _buildCustomWidget(AppTheme theme) {
    if (widget.widget == null) return [];
    return [
      widget.widget!,
      if (widget.text != null) SizedBox(width: theme.spacing.small),
    ];
  }

  Widget _buildText(AppTheme theme) {
    if (widget.text == null) return const SizedBox.shrink();
    return Flexible(
      child: Text(
        widget.text!,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: widget.size
            .getTextStyle(theme)
            .copyWith(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
