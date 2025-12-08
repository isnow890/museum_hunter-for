import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/layouts/default_layout.dart';
import '../../../core/ui/layouts/common_sliver_app_bar.dart';
import '../../../core/ui/delegates/common_sliver_app_bar_delegate.dart';
import '../../../core/ui/widgets/keep_alive_wrapper.dart';
import '../../common/widgets/async_value_widget.dart';
import '../providers/tourism_detail_provider.dart';
import '../../../core/services/analytics/analytics_provider.dart';
import '../../../core/utils/remove_html_tags.dart';
import 'widgets/tourism_info_tab.dart';
import 'widgets/tourism_detail_screen_skeleton.dart';
import '../../details/screens/widgets/naver_blog_tab.dart';
import '../../../core/ui/widgets/common_tab_bar.dart';

class TourismDetailScreen extends ConsumerWidget {
  const TourismDetailScreen({
    required this.contentId,
    required this.contentTypeId,
    super.key,
  });

  static const routeName = 'tourism-detail';

  final String contentId;
  final String contentTypeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final detail = ref.watch(
      tourismDetailProvider(contentId: contentId, contentTypeId: contentTypeId),
    );

    ref.listen(
      tourismDetailProvider(contentId: contentId, contentTypeId: contentTypeId),
      (previous, next) {
        final previousValue = previous?.valueOrNull;
        final currentValue = next.valueOrNull;
        if (currentValue != null && previousValue == null) {
          ref
              .read(analyticsServiceProvider)
              .tourDetailView(
                contentId: contentId,
                contentTypeId: contentTypeId,
              );
        }
      },
    );

    return AsyncValueWidget<TourismDetailData>(
      value: detail,
      loading: const TourismDetailScreenSkeleton(),
      onRetry: () => ref.invalidate(
        tourismDetailProvider(
          contentId: contentId,
          contentTypeId: contentTypeId,
        ),
      ),
      dataBuilder: (data) {
        final placeName = removeHtmlTags(data.common?.title ?? '');

        return DefaultTabController(
          length: 2,
          child: DefaultLayout(
            layout: LayoutConfig(backgroundColor: theme.color.onSurface),
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  const CommonSliverAppBar(title: '행사/장소 상세'),
                  SliverPersistentHeader(
                    delegate: CommonSliverAppBarDelegate(
                      CommonTabBar(
                        tabs: const [
                          CommonTab(text: '정보'),
                          CommonTab(text: '블로그'),
                        ],
                      ),
                      theme.color.onSurface,
                    ),
                    pinned: true,
                    floating: false,
                  ),
                ];
              },
              body: TabBarView(
                physics: const NeverScrollableScrollPhysics(), // 스와이프 비활성화
                children: [
                  KeepAliveWrapper(
                    child: TourismInfoTab(
                      contentId: contentId,
                      contentTypeId: contentTypeId,
                    ),
                  ),
                  KeepAliveWrapper(
                    child: NaverBlogTab(
                      placeName: placeName,
                      filters: const [
                        '⭐ 방문후기',
                        '🚗 교통/주차',
                        '👨‍👩‍👧 가족여행',
                        '📸 포토스팟',
                        '🍽️ 주변맛집',
                        '⏰ 꿀팁',
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
