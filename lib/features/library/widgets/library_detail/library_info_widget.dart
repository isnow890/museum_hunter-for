import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../data/models/library_book_info_model.dart';
import '../../providers/data4_library_provider.dart';

/// 도서관 통합정보 위젯 (단행본 수, 운영시간, 휴관일)
class LibraryInfoWidget extends ConsumerWidget {
  final LibraryBookInfoModel library;

  const LibraryInfoWidget({super.key, required this.library});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final libraryInfoAsync = ref.watch(data4LibraryLibraryInfoNotifierProvider(
      libCode: library.code,
      pageSize: 1,
    ));

    return libraryInfoAsync.when(
      data: (libraryInfoResponse) {
        if (libraryInfoResponse == null || libraryInfoResponse.libraries.isEmpty) {
          return const SizedBox.shrink();
        }

        final libraryData = libraryInfoResponse.libraries.first;
        final info = libraryData.libInfo;

        return Padding(
          padding: EdgeInsets.all(theme.spacing.large),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '도서관 정보',
                style: theme.typo.headline3.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.color.textPrimary,
                ),
              ),
              SizedBox(height: theme.spacing.medium),
              Container(
                padding: EdgeInsets.all(theme.spacing.large),
                decoration: BoxDecoration(
                  color: theme.color.cardBackground,
                  borderRadius: theme.shape.md,
                ),
                child: Column(
                  children: [
                    if (libraryData.bookCount > 0)
                      _buildInfoRow(
                        theme,
                        Icons.menu_book,
                        '총 단행본 수',
                        '${libraryData.bookCount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}권',
                      ),
                    if (libraryData.bookCount > 0 && info?.operatingTime != null)
                      Divider(height: 24, color: theme.color.hintBackground),
                    if (info?.operatingTime != null)
                      _buildInfoRow(
                        theme,
                        Icons.access_time,
                        '운영 시간',
                        info!.operatingTime!,
                      ),
                    if (info?.closed != null &&
                        (libraryData.bookCount > 0 ||
                            info?.operatingTime != null))
                      Divider(height: 24, color: theme.color.hintBackground),
                    if (info?.closed != null)
                      _buildInfoRow(
                        theme,
                        Icons.event_busy,
                        '휴관일',
                        info!.closed!,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => Padding(
        padding: EdgeInsets.all(theme.spacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 100,
              height: 20,
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: theme.shape.sm,
              ),
            ),
            SizedBox(height: theme.spacing.medium),
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: theme.color.hintBackground,
                borderRadius: theme.shape.md,
              ),
            ),
          ],
        ),
      ),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }

  Widget _buildInfoRow(
    AppTheme theme,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.color.primary),
        SizedBox(width: theme.spacing.medium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.typo.body2.copyWith(
                  color: theme.color.textSecondary,
                ),
              ),
              SizedBox(height: theme.spacing.xSmall),
              Text(
                value,
                style: theme.typo.body1.copyWith(
                  color: theme.color.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
