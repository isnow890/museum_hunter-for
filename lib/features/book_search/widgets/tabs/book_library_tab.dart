import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/location/my_location_notifier_provider.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/skeletons/app_skeletonizer.dart';
import '../../../common/widgets/async_value_widget.dart';
import '../../data/models/naver_book_models.dart';
import '../../../library/providers/nearby_library_providers.dart';
import '../../../library/data/models/library_book_info_model.dart';
import '../../../library/screens/library_map_screen.dart';
import '../../../library/screens/library_detail_screen.dart';
import '../../../../gen/assets.gen.dart';

class BookLibraryTab extends ConsumerStatefulWidget {
  const BookLibraryTab({
    super.key,
    required this.isbn,
    required this.initialBook,
  });

  final String isbn;
  final NaverBookItemModel initialBook;

  @override
  ConsumerState<BookLibraryTab> createState() => _BookLibraryTabState();
}

class _BookLibraryTabState extends ConsumerState<BookLibraryTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = ref.watch(themeServiceProvider);

    if (widget.isbn.isEmpty) {
      return _buildEmptyState(
        context,
        theme,
        icon: Icons.info_outline,
        title: '도서관 서비스를 제공하지 않습니다',
        description: 'ISBN 정보가 없어 도서관 현황을\n조회할 수 없습니다.',
      );
    }

    final locationAsync = ref.watch(myLocationNotifierProvider);

    return AsyncValueWidget(
      value: locationAsync,
      loading: _buildSkeletonLoading(theme),
      onRetry: () =>
          ref.read(myLocationNotifierProvider.notifier).refreshLocation(),
      dataBuilder: (locationState) {
        final position = locationState.position;
        final librariesAsync = ref.watch(
          nearbyLibrariesProvider(
            isbn: widget.isbn,
            lat: position.latitude,
            lng: position.longitude,
            libraryCount: 15,
          ),
        );

        return AsyncValueWidget(
          value: librariesAsync,
          loading: _buildSkeletonLoading(theme),
          emptyMessage: '주변에서 책을 소장한 도서관을 찾지 못했습니다.',
          onRetry: () => ref.invalidate(
            nearbyLibrariesProvider(
              isbn: widget.isbn,
              lat: position.latitude,
              lng: position.longitude,
              libraryCount: 15,
            ),
          ),
          dataBuilder: (libraries) {
            return Scaffold(
              backgroundColor: theme.color.onSurface,
              body: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: libraries.length + 2,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return const SizedBox(height: 12);
                  }
                  if (index == libraries.length + 1) {
                    return const SizedBox(height: 120);
                  }
                  final library = libraries[index - 1];
                  return _LibraryCard(library: library);
                },
              ),
              floatingActionButton: Padding(
                padding: const EdgeInsets.only(bottom: 0),
                child: FloatingActionButton.extended(
                  heroTag: null,
                  extendedPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 0,
                  ),
                  onPressed: () {
                    context.pushNamed(
                      LibraryMapScreen.routeName,
                      extra: {'libraries': libraries, 'isbn': widget.isbn},
                    );
                  },
                  backgroundColor: theme.color.textPrimary.withValues(alpha: 0.85),
                  icon: Image.asset(
                    Assets.images.places.mapLoading.path,
                    width: 30,
                    height: 30,
                  ),
                  label: Text(
                    '지도로 보기',
                    style: theme.typo.body1.copyWith(
                      color: theme.color.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  elevation: 4,
                ),
              ),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerFloat,
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    AppTheme theme, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.extraLarge * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: theme.color.textSecondary),
            SizedBox(height: theme.spacing.large),
            Text(
              title,
              style: theme.typo.subtitle1.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: theme.spacing.small),
            Text(
              description,
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoading(AppTheme theme) {
    return AppSkeletonizer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: 20,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const SizedBox(height: 12);
          }
          return Container(
            margin: EdgeInsets.symmetric(
              horizontal: theme.spacing.medium,
              vertical: theme.spacing.xSmall,
            ),
            child: Container(
              padding: EdgeInsets.all(theme.spacing.medium),
              decoration: BoxDecoration(
                color: theme.color.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.color.borderColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '도서관 이름이 표시됩니다',
                          style: theme.typo.subtitle2.copyWith(
                            color: theme.color.hintBackground,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '도서관 주소 정보가 표시됩니다',
                          style: theme.typo.body2.copyWith(
                            color: theme.color.hintBackground,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: theme.spacing.small,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.color.hintBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '찾기',
                          style: theme.typo.body2.copyWith(
                            color: theme.color.hintBackground,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: theme.spacing.small,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.color.hintBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '신간도서',
                          style: theme.typo.body2.copyWith(
                            color: theme.color.hintBackground,
                          ),
                        ),
                      ),
                    ],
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

class _LibraryCard extends ConsumerWidget {
  const _LibraryCard({required this.library});

  final LibraryBookInfoModel library;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: theme.spacing.medium,
        vertical: theme.spacing.xSmall,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            context.pushNamed(LibraryDetailScreen.routeName, extra: library);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(theme.spacing.medium),
            decoration: BoxDecoration(
              color: theme.color.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.color.borderColor.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        library.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: theme.color.textPrimary,
                          height: 1.4,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    library.address ?? '',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: theme.color.textSecondary,
                                      height: 1.4,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 8),
                    if (library.distance != null) ...[
                      _DistancePill(distance: library.distance!),
                      const SizedBox(width: 8),
                    ],
                    _LoanBadge(
                      hasBook: library.hasBook,
                      loanAvailable: library.loanAvailable,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DistancePill extends ConsumerWidget {
  const _DistancePill({required this.distance});

  final double distance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final distanceText = distance < 1
        ? '${(distance * 1000).toStringAsFixed(0)}m'
        : '${distance.toStringAsFixed(1)}km';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: theme.color.cardBackground,
        border: Border.all(color: theme.color.borderColor, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        distanceText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: theme.color.textSecondary,
          height: 1.2,
        ),
      ),
    );
  }
}

class _LoanBadge extends ConsumerWidget {
  const _LoanBadge({required this.hasBook, required this.loanAvailable});

  final bool hasBook;
  final bool loanAvailable;

  // library_map_screen.dart와 동일한 색상 상수
  static const Color _libraryAvailable = Color(0xFF2ECC40); // 연두색 - 대출 가능
  static const Color _libraryUnavailable = Color(0xFFE74C3C); // 빨간색 - 대출 불가
  static const Color _libraryNotOwned = Color(0xFF757575); // 회색 - 미소장

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color borderColor;
    Color backgroundColor;
    Color textColor;
    String label;

    if (!hasBook) {
      borderColor = _libraryNotOwned;
      backgroundColor = _libraryNotOwned.withValues(alpha: 0.1);
      textColor = _libraryNotOwned;
      label = '소장안함';
    } else if (loanAvailable) {
      borderColor = _libraryAvailable;
      backgroundColor = _libraryAvailable.withValues(alpha: 0.1);
      textColor = _libraryAvailable;
      label = '대출가능';
    } else {
      borderColor = _libraryUnavailable;
      backgroundColor = _libraryUnavailable.withValues(alpha: 0.1);
      textColor = _libraryUnavailable;
      label = '대출불가';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
          height: 1.2,
        ),
      ),
    );
  }
}
