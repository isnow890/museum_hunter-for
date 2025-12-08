import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../../gen/assets.gen.dart';

/// 마커 로딩 중일 때 표시되는 오버레이 위젯
class MarkerLoadingOverlay extends ConsumerWidget {
  const MarkerLoadingOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Container(
      color: theme.color.accentBlack.withValues(alpha: 0.3),
      child: Center(
        child: AppCard(
          width: 200,
          type: AppCardType.primary,
          padding: EdgeInsets.all(theme.spacing.large),
          margin: EdgeInsets.symmetric(
            horizontal: theme.spacing.extraLarge * 2,
          ),
          borderRadius: theme.shape.xl,
          border: Border.all(
            color: theme.color.borderColor.withValues(alpha: 0.1),
            width: 1,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: theme.color.accentBlack,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: theme.color.accentBlack.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Image.asset(
                    Assets.images.places.mapLoading.path,
                    width: 56,
                    height: 56,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppLoadingIndicator(
                type: AppLoadingType.dots,
                size: 12,
                color: theme.color.primary,
              ),
              const SizedBox(height: 24),
              Text(
                '지도 준비하는 중...',
                style: theme.typo.subtitle1.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '잠시만 기다려주세요!',
                style: theme.typo.body1.copyWith(
                  color: theme.color.textTertiary,

                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
