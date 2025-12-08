import 'package:flutter/material.dart';

/// 커스텀 마커 위젯 - 아이콘 위, 텍스트 아래 (기준 브랜치 구현)
class PlaceMarkerWidget extends StatelessWidget {
  const PlaceMarkerWidget({
    super.key,
    required this.placeName,
    required this.iconAssetPath,
    this.markerWidth = 124.0,
    this.markerHeight = 70.0,
    this.iconSize = 30.0,
    this.iconContainerSize,
    this.textSize = 14.0,
    this.textColor = Colors.white,
    this.backgroundColor,
    this.circleColor = Colors.white,
    this.circleShadowColor,
    this.labelShadowColor,
    this.padding = 2.0,
    this.labelHorizontalPadding = 6.0,
    this.showCircle = false,
    this.iconShadowColor,
  });

  final String placeName;
  final String iconAssetPath;
  final double markerWidth;
  final double markerHeight;
  final double iconSize;
  final double? iconContainerSize;
  final double textSize;
  final Color textColor;
  final Color? backgroundColor;
  final Color circleColor;
  final Color? circleShadowColor;
  final Color? labelShadowColor;
  final double padding;
  final double labelHorizontalPadding;
  final bool showCircle;
  final Color? iconShadowColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bgColor = backgroundColor ?? scheme.primary;
    final labelShadow =
        labelShadowColor ?? scheme.onSurface.withValues(alpha: 0.15);
    final effectiveCircleShadow =
        circleShadowColor ?? scheme.onSurface.withValues(alpha: 0.12);
    final iconDiameter = iconContainerSize ?? (iconSize + padding * 2.0);

    Widget buildIconImage() {
      return Image.asset(
        iconAssetPath,
        width: iconSize,
        height: iconSize,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(Icons.place, size: iconSize, color: Colors.red);
        },
      );
    }

    Widget buildIcon() {
      if (showCircle) {
        return Container(
          width: iconDiameter,
          height: iconDiameter,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: effectiveCircleShadow,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: EdgeInsets.all(padding),
          child: buildIconImage(),
        );
      }

      return Container(
        width: iconDiameter,
        height: iconDiameter,
        alignment: Alignment.center,
        decoration: iconShadowColor == null
            ? null
            : BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: iconShadowColor!,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
        child: buildIconImage(),
      );
    }

    return SizedBox(
      width: markerWidth,
      height: markerHeight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 아이콘(위)
          buildIcon(),
          const SizedBox(height: 3),
          // 텍스트 라벨(아래)
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: labelHorizontalPadding,
                vertical: 4.0,
              ),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: labelShadow,
                    blurRadius: 1,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Text(
                placeName,
                style: TextStyle(
                  fontSize: textSize,
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 클러스터 마커 위젯 (기준 브랜치 스타일)
class ClusterMarkerWidget extends StatelessWidget {
  const ClusterMarkerWidget({
    super.key,
    required this.count,
    this.size = 40.0,
    this.backgroundColor,
    this.textColor = Colors.white,
    this.borderColor = Colors.white,
  });

  final int count;
  final double size;
  final Color? backgroundColor;
  final Color textColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bgColor = backgroundColor ?? scheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: scheme.onSurface.withValues(alpha: 0.15),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          count.toString(),
          style: TextStyle(
            color: textColor,
            fontSize: 22.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
