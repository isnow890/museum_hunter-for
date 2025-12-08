import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown_widget/markdown_widget.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../common/widgets/async_value_widget.dart';
import '../../home/providers/writings_provider.dart';
import '../../common/models/common.dart';

class NoticeScreen extends ConsumerWidget {
  const NoticeScreen({super.key, this.expandedNoticeId});

  static const String routeName = 'notice';
  final int? expandedNoticeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(writingsProvider(writingType: 'notice'));
    final theme = ref.watch(themeServiceProvider);

    return DefaultLayout.withTitle(
      title: '공지사항',
      canBack: true,
      child: AsyncValueWidget<List<WritingsResponse>>(
        value: notices,
        dataBuilder: (data) {
          if (data.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text('등록된 공지사항이 없습니다.'),
              ),
            );
          }

          // createdAt desc 정렬
          final sortedData = [...data]
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedData.length,
            itemBuilder: (context, index) {
              final notice = sortedData[index];
              return NoticeAccordionItem(
                notice: notice,
                initiallyExpanded: expandedNoticeId == notice.seq,
              );
            },
          );
        },
        onRetry: () {
          ref.invalidate(writingsProvider(writingType: 'notice'));
        },
        loading: _buildLoadingSkeleton(theme),
      ),
    );
  }

  Widget _buildLoadingSkeleton(AppTheme theme) {
    return AppSkeletonizer(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            margin: EdgeInsets.only(bottom: theme.spacing.small),
            decoration: BoxDecoration(
              color: theme.color.cardBackground,
              borderRadius: theme.shape.lg,
              border: Border.all(
                color: theme.color.borderColor.withValues(alpha: 0.3),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(theme.spacing.large),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 20,
                          decoration: BoxDecoration(
                            color: theme.color.hintBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        SizedBox(height: theme.spacing.xSmall),
                        Container(
                          width: 100,
                          height: 14,
                          decoration: BoxDecoration(
                            color: theme.color.hintBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: theme.spacing.small),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: theme.color.hintBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class NoticeAccordionItem extends ConsumerStatefulWidget {
  final WritingsResponse notice;
  final bool initiallyExpanded;

  const NoticeAccordionItem({
    required this.notice,
    this.initiallyExpanded = false,
    super.key,
  });

  @override
  ConsumerState<NoticeAccordionItem> createState() =>
      _NoticeAccordionItemState();
}

class _NoticeAccordionItemState extends ConsumerState<NoticeAccordionItem> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeServiceProvider);

    return Container(
      margin: EdgeInsets.only(bottom: theme.spacing.small),
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        borderRadius: theme.shape.lg,
        border: Border.all(
          color: theme.color.borderColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          // 헤더 (제목과 날짜)
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            borderRadius: theme.shape.lg,
            child: Padding(
              padding: EdgeInsets.all(theme.spacing.large),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.notice.title,
                          style: theme.typo.subtitle1.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: theme.spacing.xSmall),
                        Text(
                          getTimeAgo(widget.notice.createdAt),
                          style: theme.typo.body2.copyWith(
                            color: theme.color.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: theme.color.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          // 내용 (확장되었을 때만 표시)
          if (_isExpanded) ...[
            Divider(
              height: 1,
              color: theme.color.borderColor.withValues(alpha: 0.3),
            ),
            Padding(
              padding: EdgeInsets.all(theme.spacing.large),
              child: Container(
                width: double.infinity,
                child: _buildContent(theme),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContent(AppTheme theme) {
    final content = widget.notice.contents ?? '';

    if (content.isEmpty) {
      return Text(
        '내용이 없습니다.',
        style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
      );
    }

    // 마크다운 콘텐츠 전처리
    String processedContent = content
        .replaceAll('\r\n', '\n') // Windows 줄바꿈을 Unix 스타일로 변환
        .replaceAll('\r', '\n') // Mac 스타일 줄바꿈도 Unix 스타일로 변환
        .trim();

    // 다크모드인지 확인
    final isDark = theme.brightness == Brightness.dark;

    // 마크다운 위젯 설정
    final config = isDark
        ? MarkdownConfig.darkConfig
        : MarkdownConfig.defaultConfig;

    return MarkdownWidget(
      data: processedContent,
      shrinkWrap: true,
      selectable: true,
      config: config.copy(
        configs: [
          H1Config(
            style: theme.typo.headline5.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
          H2Config(
            style: theme.typo.headline6.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.color.textPrimary,
            ),
          ),
          H3Config(
            style: theme.typo.subtitle1.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.color.textPrimary,
            ),
          ),
          PConfig(
            textStyle: theme.typo.body1.copyWith(
              color: theme.color.textPrimary,
              height: 1.6,
            ),
          ),
          CodeConfig(
            style: theme.typo.body2.copyWith(
              fontFamily: 'monospace',
              color: theme.color.textPrimary,
            ),
          ),
          isDark
              ? PreConfig.darkConfig.copy(
                  textStyle: theme.typo.body2.copyWith(
                    fontFamily: 'monospace',
                    color: theme.color.textPrimary,
                  ),
                )
              : const PreConfig().copy(
                  textStyle: theme.typo.body2.copyWith(
                    fontFamily: 'monospace',
                    color: theme.color.textPrimary,
                  ),
                ),
          LinkConfig(
            style: theme.typo.body1.copyWith(
              color: theme.color.primary,
              decoration: TextDecoration.underline,
            ),
            onTap: (url) {
              // TODO: Handle link tap if needed
            },
          ),
        ],
      ),
    );
  }
}
