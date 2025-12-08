import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/theme/foundation/app_theme.dart';
import '../../../../../core/theme/theme_provider.dart';
import '../../../../../core/ui/feedback/feedback_widgets.dart';
import '../../../../places/ui/components/place_type_icon_text.dart';
import '../../../../visited/providers/visited_notifier_provider.dart';
import '../../../../../core/ui/buttons/map_navigation_buttons.dart';
import '../../../../places/models/places.dart';
import '../../../../places/ui/components/one_word_text.dart';
import '../../../../../gen/assets.gen.dart';
import '../../../../common/widgets/compact_weather_widget.dart';

class PlaceTextualInfoSection extends ConsumerWidget {
  final FetchPlacesResponse model;
  const PlaceTextualInfoSection({super.key, required this.model});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final linkActions = _buildLinkActions(model);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPlaceTypeRow(theme),
        SizedBox(height: theme.spacing.extraSmall),
        _buildPlaceName(theme),
        SizedBox(height: theme.spacing.small),
        _buildOneWordSection(theme),
        _buildAddressDistance(theme),
        SizedBox(height: theme.spacing.extraLarge),
        _VisitedSection(model: model),
        _WarningSection(model: model),
        _buildLinksSection(theme, linkActions),
        SizedBox(height: theme.spacing.extraLarge),
        _buildWeatherSection(theme),
        SizedBox(height: theme.spacing.medium),
        _buildMapSection(theme),
      ],
    );
  }

  Widget _buildPlaceTypeRow(AppTheme theme) {
    return PlaceTypeIconText(
      placeType: model.placeType,
      iconSize: 18,
      textStyle: theme.typo.subtitle2.copyWith(
        color: theme.color.textSecondary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      gap: theme.spacing.extraSmall,
    );
  }

  Widget _buildPlaceName(AppTheme theme) {
    return Text(
      model.placeName,
      style: theme.typo.headline5.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildOneWordSection(AppTheme theme) {
    final oneWord = model.aiAnalysis?.oneWord;
    if (oneWord == null || oneWord.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OneWordText(
          oneWord: oneWord,
          maxLines: 2,
          textStyle: theme.typo.subtitle2.copyWith(
            color: theme.color.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: theme.spacing.small),
      ],
    );
  }

  Widget _buildAddressDistance(AppTheme theme) {
    return Text(
      '${model.address} · ${model.distance}km',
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
        Text(
          '주요 링크',
          style: theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: theme.spacing.small),
        Wrap(
          spacing: theme.spacing.small,
          runSpacing: theme.spacing.small,
          children: linkActions
              .map((action) => _LinkPill(action: action))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildWeatherSection(AppTheme theme) {
    return CompactWeatherWidget(
      latitude: model.latitude,
      longitude: model.longitude,
      shortAddress: model.shortAddress,
    );
  }

  Widget _buildMapSection(AppTheme theme) {
    return Column(
      children: [
        SizedBox(height: theme.spacing.small),
        MapNavigationButtons(
          placeName: model.placeName,
          latitude: model.latitude,
          longitude: model.longitude,
        ),
      ],
    );
  }
}

List<_LinkAction> _buildLinkActions(FetchPlacesResponse model) {
  final actions = <_LinkAction>[];
  final isLibrary = model.placeType == 7;

  void addAction({
    required String? url,
    required String label,
    IconData? icon,
  }) {
    final trimmed = url?.trim();
    if (trimmed == null || trimmed.isEmpty) return;
    actions.add(_LinkAction(label: label, url: trimmed, icon: icon));
  }

  // 연락처 추가 (도서관 아닐 때만)
  if (!isLibrary && (model.telNo?.isNotEmpty ?? false)) {
    addAction(
      url: 'tel:${model.telNo}',
      label: model.telNo!,
      icon: Icons.phone_outlined,
    );
  }

  addAction(
    url: model.viewingComeToUrl,
    label: '오시는 길',
    icon: Icons.directions_walk_outlined,
  );
  addAction(url: model.siteUrl, label: '웹사이트', icon: Icons.language_outlined);
  addAction(
    url: model.viewingGuideUrl,
    label: '관람정보',
    icon: Icons.info_outline,
  );
  addAction(
    url: model.reservationUrl,
    label: '예약하기',
    icon: Icons.calendar_month_outlined,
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

class _VisitedSection extends ConsumerWidget {
  final FetchPlacesResponse model;
  const _VisitedSection({required this.model});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 실시간 방문 상태 확인
    final visitedState = ref.watch(visitedStateProvider);
    final isCurrentlyVisited = visitedState[model.placeNo] ?? false;

    if (!isCurrentlyVisited) return const SizedBox.shrink();

    final visitedDateText = _getVisitedDateText(ref, model.placeNo);
    if (visitedDateText == null) return const SizedBox.shrink();

    final theme = ref.watch(themeServiceProvider);

    return Container(
      margin: EdgeInsets.only(bottom: theme.spacing.small),
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.medium,
        vertical: theme.spacing.small,
      ),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: theme.shape.md,
      ),
      child: Row(
        children: [
          Assets.images.places.types.visited.image(width: 20, height: 20),
          SizedBox(width: theme.spacing.small),
          Expanded(
            child: Text(
              visitedDateText,
              style: theme.typo.body2.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String? _getVisitedDateText(WidgetRef ref, int placeNo) {
    final visitedListAsync = ref.watch(visitedListProvider);
    return visitedListAsync.when(
      data: (visitedList) {
        try {
          final visitedItem = visitedList.firstWhere(
            (item) => item.placeNo == placeNo,
          );
          final visitedDate = visitedItem.createdAt;
          final now = DateTime.now();
          final isCurrentYear = visitedDate.year == now.year;
          if (isCurrentYear) {
            return '올해 ${visitedDate.month}월 ${visitedDate.day}일에 가봤어요 ✅';
          } else {
            return '${visitedDate.year}년 ${visitedDate.month}월 ${visitedDate.day}일에 가봤어요 ✅';
          }
        } catch (_) {
          return null;
        }
      },
      error: (_, __) => null,
      loading: () => null,
    );
  }
}

class _WarningSection extends ConsumerWidget {
  final FetchPlacesResponse model;
  const _WarningSection({required this.model});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (model.warningText == null || model.warningText!.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = ref.watch(themeServiceProvider);

    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.medium,
            vertical: theme.spacing.small,
          ),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.1),
            borderRadius: theme.shape.md,
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    Assets.images.places.announcement.path,
                    width: 20,
                    height: 20,
                  ),
                  SizedBox(width: theme.spacing.small),
                  Expanded(
                    child: Text(
                      model.warningText!,
                      style: theme.typo.body2.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: theme.spacing.medium),
      ],
    );
  }
}
