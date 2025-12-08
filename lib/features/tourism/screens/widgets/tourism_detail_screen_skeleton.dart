import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/layouts/default_layout.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../details/screens/helpers/details_constants.dart';

class TourismDetailScreenSkeleton extends ConsumerWidget {
  const TourismDetailScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return DefaultLayout.withTitle(
      title: '행사/장소 상세',
      canBack: true,
      child: AppSkeletonizer(
        child: Column(
          children: [
            _buildTabBar(theme),
            Expanded(child: _buildScrollContent(theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(AppTheme theme) {
    return Container(
      color: theme.color.onSurface,
      height: DetailsConstants.tabHeight,
      child: Row(
        children: ['정보', '블로그']
            .asMap()
            .entries
            .map(
              (entry) => Expanded(
                child: Center(
                  child: Text(
                    entry.value,
                    style: theme.typo.subtitle2.copyWith(
                      color: theme.color.hintBackground,
                      fontWeight: entry.key == 0 ? FontWeight.bold : null,
                    ),
                  ),
                ),
              ),
            )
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
        bottom: theme.spacing.extraLarge,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageSkeleton(theme),
          SizedBox(height: theme.spacing.large),
          _buildTitleSection(theme),
          SizedBox(height: theme.spacing.medium),
          _buildPhoneRow(theme),
          SizedBox(height: theme.spacing.medium),
          _buildMapButtons(theme),
          SizedBox(height: theme.spacing.medium),
          _buildDescriptions(theme),
          SizedBox(height: theme.spacing.large),
          _buildUsageSection(theme),
          SizedBox(height: theme.spacing.large),
          _buildScheduleSection(theme),
        ],
      ),
    );
  }

  Widget _buildImageSkeleton(AppTheme theme) {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        color: theme.color.hintBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Icon(Icons.image, size: 64, color: theme.color.hintBackground),
      ),
    );
  }

  Widget _buildTitleSection(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '관광지 이름이 여기에 표시됩니다',
          style: theme.typo.headline3.copyWith(
            color: theme.color.hintBackground,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 2,
        ),
        SizedBox(height: theme.spacing.small),
        Text(
          '서울시 종로구 주소가 표시됩니다',
          style: theme.typo.body1.copyWith(color: theme.color.hintBackground),
          maxLines: 1,
        ),
        SizedBox(height: theme.spacing.extraSmall),
        Text(
          '자료 제공: 한국관광공사',
          style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
        ),
      ],
    );
  }

  Widget _buildPhoneRow(AppTheme theme) {
    return Row(
      children: [
        Icon(Icons.phone, size: 18, color: theme.color.hintBackground),
        SizedBox(width: theme.spacing.extraSmall),
        Text(
          '02-1234-5678',
          style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
        ),
      ],
    );
  }

  Widget _buildMapButtons(AppTheme theme) {
    const labels = ['구글맵', '카카오맵', '네이버'];
    return Row(
      children: labels
          .asMap()
          .entries
          .map(
            (entry) => Expanded(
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
            ),
          )
          .toList(),
    );
  }

  Widget _buildDescriptions(AppTheme theme) {
    const descriptions = [
      '관광지의 상세한 설명이 여기에 표시됩니다. 관광지에 대한 다양한 정보를 확인할 수 있습니다.',
      '관광지의 역사와 문화, 그리고 방문객들을 위한 안내 정보가 포함되어 있습니다.',
      '가족 단위 방문객들에게 유익한 체험 프로그램도 운영하고 있습니다.',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: descriptions
          .map(
            (desc) => Padding(
              padding: EdgeInsets.only(bottom: theme.spacing.small),
              child: Text(
                desc,
                style: theme.typo.body2.copyWith(
                  color: theme.color.hintBackground,
                ),
                maxLines: 1,
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildUsageSection(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '이용 안내',
          style: theme.typo.subtitle1.copyWith(
            color: theme.color.hintBackground,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: theme.spacing.small),
        Text(
          '운영시간',
          style: theme.typo.subtitle2.copyWith(
            color: theme.color.hintBackground,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: theme.spacing.extraSmall),
        Text(
          '평일 09:00 - 18:00',
          style: theme.typo.body2.copyWith(color: theme.color.hintBackground),
        ),
      ],
    );
  }

  Widget _buildScheduleSection(AppTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '세부 일정',
          style: theme.typo.subtitle1.copyWith(
            color: theme.color.hintBackground,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: theme.spacing.small),
        ...List.generate(2, (index) => _buildScheduleCard(theme)),
      ],
    );
  }

  Widget _buildScheduleCard(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.only(bottom: theme.spacing.small),
      child: Container(
        padding: EdgeInsets.all(theme.spacing.medium),
        decoration: BoxDecoration(
          color: theme.color.onSurface,
          borderRadius: theme.shape.lg,
          boxShadow: theme.deco.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '행사 프로그램 제목이 표시됩니다',
              style: theme.typo.subtitle2.copyWith(
                color: theme.color.hintBackground,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
            ),
            SizedBox(height: theme.spacing.extraSmall),
            Text(
              '2024.01.01 - 2024.12.31',
              style: theme.typo.body2.copyWith(
                color: theme.color.hintBackground,
              ),
            ),
            SizedBox(height: theme.spacing.small),
            Text(
              '프로그램에 대한 상세한 설명이 여기에 표시됩니다.',
              style: theme.typo.body2.copyWith(
                color: theme.color.hintBackground,
              ),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
