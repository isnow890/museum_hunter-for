import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../common/models/common.dart';
import '../../../common/widgets/async_value_widget.dart';
import '../../providers/writings_provider.dart';
import '../../../mypage/screens/notice_screen.dart';

class MiddleInformationBanner extends ConsumerStatefulWidget {
  final bool hasBorderRadius;
  final String writingType;

  const MiddleInformationBanner({
    super.key,
    this.hasBorderRadius = true,
    required this.writingType,
  });

  @override
  ConsumerState<MiddleInformationBanner> createState() =>
      _MiddleInformationBannerState();
}

class _MiddleInformationBannerState
    extends ConsumerState<MiddleInformationBanner>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = ref.watch(themeServiceProvider);
    final state = ref.watch(writingsProvider(writingType: widget.writingType));

    return AsyncValueWidget<List<WritingsResponse>?>(
      value: state,
      dataBuilder: (data) {
        if (data == null || data.isEmpty) return const SizedBox.shrink();

        final sortedData = [...data]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final visibleItems = sortedData.take(3).toList();

        return Column(
          children: List.generate(visibleItems.length, (index) {
            return _buildBannerItem(
              context,
              theme,
              visibleItems[index],
              isLast: index == visibleItems.length - 1,
            );
          }),
        );
      },
      onRetry: () {
        ref.invalidate(writingsProvider(writingType: widget.writingType));
      },
      loading: AppSkeletonizer(
        child: Column(
          children: List.generate(3, (index) {
            return _buildSkeletonItem(theme, index, isLast: index == 2);
          }),
        ),
      ),
    );
  }

  Widget _buildBannerItem(
    BuildContext context,
    AppTheme theme,
    WritingsResponse writing, {
    required bool isLast,
  }) {
    final borderRadius =
        widget.hasBorderRadius ? theme.shape.lg : BorderRadius.zero;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : theme.spacing.small),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.color.cardBackground,
          borderRadius: borderRadius,
          boxShadow: widget.hasBorderRadius ? theme.deco.cardShadow : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: borderRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: () {
              context.pushNamed(
                NoticeScreen.routeName,
                queryParameters: {'id': writing.seq.toString()},
              );
            },
            child: _buildBannerContent(theme, writing.title),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonItem(AppTheme theme, int index, {required bool isLast}) {
    final borderRadius =
        widget.hasBorderRadius ? theme.shape.lg : BorderRadius.zero;
    final writing = WritingsResponse(
      seq: index,
      createdAt: DateTime.now(),
      writingType: widget.writingType,
      writingSubType: 'skeleton',
      imageUrl: '',
      title: '공지사항을 불러오는 중입니다',
    );

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : theme.spacing.small),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.color.cardBackground,
          borderRadius: borderRadius,
          boxShadow: widget.hasBorderRadius ? theme.deco.cardShadow : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: borderRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: () {},
            child: _buildBannerContent(theme, writing.title),
          ),
        ),
      ),
    );
  }

  Widget _buildBannerContent(AppTheme theme, String title) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: theme.spacing.medium,
        horizontal: theme.spacing.large,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.typo.subtitle1.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: theme.color.textSecondary,
            size: 20,
          ),
        ],
      ),
    );
  }
}
