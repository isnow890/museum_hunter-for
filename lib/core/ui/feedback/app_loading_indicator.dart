import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/theme_provider.dart';
import '../../theme/foundation/app_theme.dart';

// ============================================================================
// 로딩 인디케이터 관련 위젯들 (통합)
// ============================================================================

/// 커스텀 스타일 원형 로딩 인디케이터
class CustomLoadingIndicator extends ConsumerWidget {
  const CustomLoadingIndicator({
    this.size = 40.0,
    this.strokeWidth = 4.0,
    super.key,
  });

  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Center(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(theme.spacing.xSmall),
        decoration: BoxDecoration(
          color: theme.color.hintBackground,
          borderRadius: theme.shape.md,
          boxShadow: [
            BoxShadow(
              color: theme.color.accentBlack.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          valueColor: AlwaysStoppedAnimation<Color>(theme.color.primary),
        ),
      ),
    );
  }
}

/// 앱 전체에서 사용하는 통합 로딩 인디케이터
///
/// 사용 예시:
/// ```dart
/// AppLoadingIndicator(
///   type: AppLoadingType.circular,
///   message: '데이터를 불러오는 중...',
/// )
/// ```
class AppLoadingIndicator extends ConsumerWidget {
  final AppLoadingType type;
  final String? message;
  final double? size;
  final Color? color;
  final double? strokeWidth;
  final bool center;

  const AppLoadingIndicator({
    Key? key,
    this.type = AppLoadingType.circular,
    this.message,
    this.size,
    this.color,
    this.strokeWidth,
    this.center = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    Widget loadingWidget = _buildLoadingWidget(theme);

    if (message != null) {
      loadingWidget = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          loadingWidget,
          SizedBox(height: theme.spacing.large),
          Text(
            message!,
            style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    if (center) {
      return Center(child: loadingWidget);
    }

    return loadingWidget;
  }

  // 변경: Theme 타입을 명확히(AppTheme)
  Widget _buildLoadingWidget(AppTheme theme) {
    switch (type) {
      case AppLoadingType.circular:
        return CustomLoadingIndicator(
          size: size ?? 40.0,
          strokeWidth: strokeWidth ?? 4.0,
        );

      case AppLoadingType.circularSmall:
        return SizedBox(
          width: size ?? 24,
          height: size ?? 24,
          child: CircularProgressIndicator(
            strokeWidth: strokeWidth ?? 2.0,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? theme.color.primary,
            ),
          ),
        );

      case AppLoadingType.linear:
        return SizedBox(
          width: size ?? 200,
          child: LinearProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? theme.color.primary,
            ),
          ),
        );

      case AppLoadingType.minimal:
        return SizedBox(
          width: size ?? 20,
          height: size ?? 20,
          child: CircularProgressIndicator(
            strokeWidth: strokeWidth ?? 1.5,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? theme.color.primary,
            ),
          ),
        );

      case AppLoadingType.dots:
        return _DotsLoadingIndicator(
          color: color ?? theme.color.primary,
          size: size ?? 8.0,
        );
    }
  }
}

/// 로딩 타입 열거형
enum AppLoadingType {
  /// 기본 원형 로딩 (CustomLoadingIndicator 사용)
  circular,

  /// 작은 원형 로딩
  circularSmall,

  /// 선형 프로그레스바
  linear,

  /// 최소한의 작은 로딩
  minimal,

  /// 점 애니메이션 로딩
  dots,
}

/// 점 애니메이션 로딩 위젯
class _DotsLoadingIndicator extends StatefulWidget {
  final Color color;
  final double size;

  const _DotsLoadingIndicator({required this.color, required this.size});

  @override
  State<_DotsLoadingIndicator> createState() => _DotsLoadingIndicatorState();
}

class _DotsLoadingIndicatorState extends State<_DotsLoadingIndicator>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _animations = List.generate(3, (index) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(
            index * 0.2,
            (index * 0.2) + 0.6,
            curve: Curves.easeInOut,
          ),
        ),
      );
    });

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: widget.size * 0.1),
              child: Transform.scale(
                scale: 0.5 + (_animations[index].value * 0.5),
                child: Container(
                  width: widget.size * 0.6,
                  height: widget.size * 0.6,
                  decoration: BoxDecoration(
                    color: widget.color.withValues(
                      alpha: 0.3 + (_animations[index].value * 0.7),
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

// ============================================================================
// 특정 용도별 로딩 위젯들 (Page, Button, ListItem, Inline)
// ============================================================================

/// 페이지 전체 로딩
class PageLoadingIndicator extends ConsumerWidget {
  final String? message;

  const PageLoadingIndicator({Key? key, this.message}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppLoadingIndicator(type: AppLoadingType.circular);
  }
}

/// 버튼 내부 로딩
class ButtonLoadingIndicator extends ConsumerWidget {
  const ButtonLoadingIndicator({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppLoadingIndicator(
      type: AppLoadingType.circularSmall,
      size: 20,
      strokeWidth: 2,
      center: false,
    );
  }
}

/// 리스트 아이템 로딩
class ListItemLoadingIndicator extends ConsumerWidget {
  const ListItemLoadingIndicator({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Center(
      child: SizedBox(
        width: 24,
        height: 24,
        child: AppLoadingIndicator(
          type: AppLoadingType.circular,
          center: false,
        ),
      ),
    );
  }
}

/// 인라인 로딩 (텍스트 옆 등)
class InlineLoadingIndicator extends ConsumerWidget {
  const InlineLoadingIndicator({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppLoadingIndicator(
      type: AppLoadingType.dots,
      size: 6,
      center: false,
    );
  }
}
