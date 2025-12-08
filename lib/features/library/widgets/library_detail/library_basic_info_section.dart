import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/dialogs/base_dialog.dart';
import '../../data/models/library_book_info_model.dart';
import '../../../../core/ui/buttons/map_navigation_buttons.dart';

class LibraryBasicInfoSection extends ConsumerWidget {
  final LibraryBookInfoModel library;

  const LibraryBasicInfoSection({super.key, required this.library});

  Future<void> _launchTel(
    BuildContext context,
    WidgetRef ref,
    String tel,
  ) async {
    try {
      final uri = Uri.parse('tel:$tel');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      if (context.mounted) {
        final theme = ref.read(themeServiceProvider);
        showBaseDialog(
          context: context,
          title: '오류',
          content: Text(
            '전화 연결에 실패했습니다.',
            style: theme.typo.body1.copyWith(color: theme.color.textPrimary),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  backgroundColor: theme.color.primary,
                  foregroundColor: theme.color.onPrimary,
                  padding: EdgeInsets.symmetric(vertical: theme.spacing.medium),
                  shape: RoundedRectangleBorder(borderRadius: theme.shape.md),
                ),
                child: Text(
                  '확인',
                  style: theme.typo.body1.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
      }
    }
  }

  Future<void> _launchHomepage(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('브라우저 실행 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    return Container(
      decoration: BoxDecoration(color: theme.color.onSurface),
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.extraLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, ref, theme),
            SizedBox(height: theme.spacing.large),
            _buildAddressRow(context, theme),
            _buildTelRow(context, ref, theme),
            _buildHomepageRow(context, theme),
            _buildOperatingHoursRow(context, theme),
            _buildMapButtons(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, AppTheme theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            library.name,
            style: theme.typo.headline1.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.color.textPrimary,
            ),
          ),
        ),
        if (library.distance != null) ...[
          _buildDistanceBadge(theme, library.distance!),
          SizedBox(width: theme.spacing.small),
        ],
      ],
    );
  }

  Widget _buildAddressRow(BuildContext context, AppTheme theme) {
    if (library.address == null || library.address!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        _buildInfoRow(
          context,
          theme,
          Icons.location_on_outlined,
          library.address!,
          onTap: null,
          isAddress: true,
        ),
        SizedBox(height: theme.spacing.large),
      ],
    );
  }

  Widget _buildTelRow(BuildContext context, WidgetRef ref, AppTheme theme) {
    if (library.tel == null || library.tel!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        _buildInfoRow(
          context,
          theme,
          Icons.phone_outlined,
          library.tel!,
          onTap: () => _launchTel(context, ref, library.tel!),
        ),
        SizedBox(height: theme.spacing.large),
      ],
    );
  }

  Widget _buildHomepageRow(BuildContext context, AppTheme theme) {
    if (library.homepage == null || library.homepage!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        _buildInfoRow(
          context,
          theme,
          Icons.language_outlined,
          '홈페이지',
          onTap: () => _launchHomepage(library.homepage!),
        ),
        SizedBox(height: theme.spacing.large),
      ],
    );
  }

  Widget _buildOperatingHoursRow(BuildContext context, AppTheme theme) {
    if (library.openHours == null || library.openHours!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        _buildInfoRow(
          context,
          theme,
          Icons.access_time_outlined,
          library.openHours!,
          onTap: null,
        ),
        SizedBox(height: theme.spacing.large),
      ],
    );
  }

  Widget _buildMapButtons(AppTheme theme) {
    if (library.latitude == null || library.longitude == null) {
      return const SizedBox.shrink();
    }
    return MapNavigationButtons(
      placeName: library.name,
      latitude: library.latitude!,
      longitude: library.longitude!,
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    AppTheme theme,
    IconData icon,
    String text, {
    VoidCallback? onTap,
    bool isAddress = false,
  }) {
    final isClickable = onTap != null;

    return InkWell(
      onTap: onTap,
      borderRadius: theme.shape.md,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: theme.spacing.xSmall),
        child: Row(
          children: [
            Icon(icon, size: 20, color: theme.color.textSecondary),
            SizedBox(width: theme.spacing.medium),
            Expanded(
              child: Text(
                text,
                style: theme.typo.body1.copyWith(
                  color: theme.color.textPrimary,
                ),
              ),
            ),
            // if (isAddress)
            //   IconButton(
            //     icon: Icon(
            //       Icons.copy,
            //       size: 18,
            //       color: theme.color.textSecondary,
            //     ),
            //     tooltip: '주소 복사',
            //     onPressed: () async {
            //       await Clipboard.setData(ClipboardData(text: text));
            //       showToast('주소가 복사되었습니다');
            //     },
            //   ),
            if (isClickable)
              Icon(
                Icons.chevron_right,
                size: 20,
                color: theme.color.textSecondary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDistanceBadge(AppTheme theme, double distance) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.small,
        vertical: theme.spacing.xSmall,
      ),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
        borderRadius: theme.shape.sm,
        border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
      ),
      child: Text(
        '${distance.toStringAsFixed(1)}km',
        style: theme.typo.body2.copyWith(
          fontWeight: FontWeight.w600,
          color: Colors.blue,
        ),
      ),
    );
  }
}
