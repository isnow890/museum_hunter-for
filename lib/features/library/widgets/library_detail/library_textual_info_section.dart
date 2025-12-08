import '../../../../core/theme/foundation/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../places/ui/components/place_type_icon_text.dart';
import '../../../../../core/ui/buttons/map_navigation_buttons.dart';
import '../../data/models/library_book_info_model.dart';

/// 도서관용 정보 표시 위젯 - PlaceTextualInfoSection 스타일 기반
class LibraryTextualInfoSection extends ConsumerWidget {
  const LibraryTextualInfoSection({required this.library, super.key});

  final LibraryBookInfoModel library;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final linkActions = _buildLinkActions(library);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPlaceTypeRow(theme),
        SizedBox(height: theme.spacing.extraSmall),
        _buildLibraryName(theme),
        SizedBox(height: theme.spacing.small),
        _buildAddressDistance(theme),
        SizedBox(height: theme.spacing.extraLarge),
        _buildLinksSection(theme, linkActions),
        _buildOperatingHours(theme),
        SizedBox(height: theme.spacing.extraLarge),
        _buildMapButtons(theme),
      ],
    );
  }

  Widget _buildPlaceTypeRow(AppTheme theme) {
    return PlaceTypeIconText(
      placeType: 7,
      iconSize: 18,
      textStyle: theme.typo.subtitle2.copyWith(
        color: theme.color.textSecondary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      gap: theme.spacing.extraSmall,
    );
  }

  Widget _buildLibraryName(AppTheme theme) {
    return Text(
      library.name,
      style: theme.typo.headline5.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildAddressDistance(AppTheme theme) {
    final addressText = library.distance != null
        ? '${library.address ?? ''} · ${library.distance!.toStringAsFixed(1)}km'
        : (library.address ?? '');
    return Text(
      addressText,
      style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
    );
  }

  Widget _buildLinksSection(AppTheme theme, List<_LinkAction> linkActions) {
    if (linkActions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: theme.spacing.extraLarge),
        Text(
          '주요 링크',
          style: theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: theme.spacing.small),
        Wrap(
          spacing: theme.spacing.small,
          runSpacing: theme.spacing.small,
          children: linkActions.map((action) => _LinkPill(action: action)).toList(),
        ),
      ],
    );
  }

  Widget _buildOperatingHours(AppTheme theme) {
    if (library.openHours == null || library.openHours!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: theme.spacing.extraLarge),
        Text(
          '운영 시간',
          style: theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: theme.spacing.small),
        Text(
          library.openHours!,
          style: theme.typo.body1.copyWith(color: theme.color.textSecondary),
        ),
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
}

List<_LinkAction> _buildLinkActions(LibraryBookInfoModel library) {
  final actions = <_LinkAction>[];

  void addAction({
    required String? url,
    required String label,
    IconData? icon,
  }) {
    final trimmed = url?.trim();
    if (trimmed == null || trimmed.isEmpty) return;
    actions.add(_LinkAction(label: label, url: trimmed, icon: icon));
  }

  // 연락처를 tel: URL로 추가
  if (library.tel != null && library.tel!.isNotEmpty) {
    addAction(
      url: 'tel:${library.tel}',
      label: library.tel!,
      icon: Icons.phone,
    );
  }

  // 홈페이지 추가
  addAction(
    url: library.homepage,
    label: '웹사이트',
    icon: Icons.language_outlined,
  );

  return actions;
}

class _LinkAction {
  _LinkAction({required this.label, required this.url, this.icon});

  final String label;
  final String url;
  final IconData? icon;
}

class _LinkPill extends ConsumerWidget {
  const _LinkPill({required this.action});

  final _LinkAction action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    return InkWell(
      onTap: () async {
        final uri = Uri.parse(action.url);
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!ok && context.mounted) {
          showToastMessage(context, '링크를 열 수 없습니다.');
        }
      },
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.medium,
          vertical: theme.spacing.small,
        ),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: theme.color.textPrimary),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (action.icon != null) ...[
              Icon(action.icon, size: 16, color: theme.color.textSecondary),
              SizedBox(width: theme.spacing.extraSmall),
            ],
            Text(
              action.label,
              style: theme.typo.body2.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.color.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
