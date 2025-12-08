import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/layouts/default_layout.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';

class DetailsScreenSkeleton extends ConsumerWidget {
  const DetailsScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return DefaultLayout.withTitle(
      title: '',
      canBack: true,
      actions: _buildAppBarActions(theme),
      child: AppSkeletonizer(
        child: Column(
          children: [
            _buildTabBar(theme),
            Expanded(
              child: Stack(
                children: [
                  _buildScrollContent(theme),
                  _buildBottomButtons(theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAppBarActions(AppTheme theme) {
    return [
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: theme.color.hintBackground,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: theme.color.hintBackground,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    ];
  }

  Widget _buildTabBar(AppTheme theme) {
    const tabs = ['정보', 'AI분석', '블로그', '주변'];
    return Container(
      color: theme.color.onSurface,
      height: 48,
      child: Row(
        children: tabs
            .map((tab) => Expanded(
                  child: Center(
                    child: Text(
                      tab,
                      style: theme.typo.subtitle2.copyWith(
                        color: theme.color.hintBackground,
                        fontWeight: tab == '정보' ? FontWeight.bold : null,
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildScrollContent(AppTheme theme) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: theme.spacing.medium,
        right: theme.spacing.medium,
        top: theme.spacing.medium,
        bottom: theme.spacing.extraLarge * 2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageSkeleton(theme),
          SizedBox(height: theme.spacing.large),
          _buildTitleRow(theme),
          SizedBox(height: theme.spacing.small),
          _buildAddressDistance(theme),
          SizedBox(height: theme.spacing.small),
          _buildRating(theme),
          SizedBox(height: theme.spacing.large),
          _buildTypePills(theme),
          SizedBox(height: theme.spacing.extraLarge),
          _buildAddressSection(theme),
          SizedBox(height: theme.spacing.large),
          _buildDirectionsSection(theme),
          SizedBox(height: theme.spacing.extraLarge),
          _buildMapSkeleton(theme),
          SizedBox(height: theme.spacing.extraLarge),
          _buildMapButtons(theme),
          SizedBox(height: theme.spacing.large),
          _buildPhoneRow(theme),
        ],
      ),
    );
  }

  Widget _buildImageSkeleton(AppTheme theme) {
    return Container(
      width: double.infinity,
      height: 240,
      decoration: BoxDecoration(
        color: theme.color.hintBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(Icons.image, size: 64, color: theme.color.hintBackground),
      ),
    );
  }

  Widget _buildTitleRow(AppTheme theme) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '박물관 이름이 여기에 표시됩니다',
            style: theme.typo.headline4.copyWith(
              color: theme.color.hintBackground,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
          ),
        ),
        SizedBox(width: theme.spacing.small),
        Container(
          width: 60,
          height: 24,
          decoration: BoxDecoration(
            color: theme.color.hintBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              '방문',
              style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressDistance(AppTheme theme) {
    return Text(
      '서울시 종로구 주소 • 1.5km',
      style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
      maxLines: 1,
    );
  }

  Widget _buildRating(AppTheme theme) {
    return Row(
      children: [
        Icon(Icons.star, size: 16, color: theme.color.hintBackground),
        const SizedBox(width: 4),
        Text(
          '4.5 (123)',
          style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
        ),
      ],
    );
  }

  Widget _buildTypePills(AppTheme theme) {
    return Row(
      children: ['박물관', '문화']
          .map((label) => Padding(
                padding: EdgeInsets.only(right: theme.spacing.small),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: theme.spacing.small,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.color.hintBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    label,
                    style: theme.typo.body2.copyWith(
                      color: theme.color.hintBackground,
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildAddressSection(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '주소',
          style: theme.typo.subtitle2.copyWith(
            color: theme.color.hintBackground,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: theme.spacing.small),
        Row(
          children: [
            Expanded(
              child: Text(
                '서울시 종로구 사직로 161',
                style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
                maxLines: 1,
              ),
            ),
            SizedBox(width: theme.spacing.small),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.small,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.copy, size: 14, color: theme.color.hintBackground),
                  const SizedBox(width: 4),
                  Text(
                    '복사',
                    style: theme.typo.body2.copyWith(
                      color: theme.color.hintBackground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDirectionsSection(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '오시는 길',
          style: theme.typo.subtitle2.copyWith(
            color: theme.color.hintBackground,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: theme.spacing.small),
        Text(
          '지하철 3호선 경복궁역 5번 출구',
          style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
          maxLines: 1,
        ),
      ],
    );
  }

  Widget _buildMapSkeleton(AppTheme theme) {
    return Container(
      width: double.infinity,
      height: 250,
      decoration: BoxDecoration(
        color: theme.color.hintBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(Icons.map, size: 64, color: theme.color.hintBackground),
      ),
    );
  }

  Widget _buildMapButtons(AppTheme theme) {
    const labels = ['구글맵', '카카오맵', '네이버'];
    return Row(
      children: labels
          .asMap()
          .entries
          .map((entry) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: entry.key == 0 ? 0 : theme.spacing.small / 2,
                    right: entry.key == labels.length - 1
                        ? 0
                        : theme.spacing.small / 2,
                  ),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: theme.color.hintBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        entry.value,
                        style: theme.typo.body2.copyWith(
                          color: theme.color.hintBackground,
                        ),
                      ),
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildPhoneRow(AppTheme theme) {
    return Row(
      children: [
        Icon(Icons.phone, size: 20, color: theme.color.hintBackground),
        SizedBox(width: theme.spacing.small),
        Text(
          '02-1234-5678',
          style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
        ),
      ],
    );
  }

  Widget _buildBottomButtons(AppTheme theme) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.large,
          vertical: theme.spacing.small,
        ),
        decoration: BoxDecoration(color: theme.color.onSurface),
        child: Column(
          children: [
            Row(
              children: ['공유하기', '길찾기']
                  .asMap()
                  .entries
                  .map((entry) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: entry.key == 0 ? 0 : theme.spacing.small / 2,
                            right: entry.key == 1 ? 0 : theme.spacing.small / 2,
                          ),
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: theme.color.hintBackground,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                entry.value,
                                style: theme.typo.button.copyWith(
                                  color: theme.color.hintBackground,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
            SizedBox(height: theme.spacing.small),
          ],
        ),
      ),
    );
  }
}
