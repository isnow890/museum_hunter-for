import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/foundation/app_theme.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/ui/base/app_card.dart';
import '../../../../core/ui/images/custom_cached_network_image_widget.dart';
import '../../../../core/ui/buttons/map_navigation_buttons.dart';
import '../../../../core/ui/feedback/app_loading_indicator.dart';
import '../../../common/widgets/async_value_widget.dart';
import '../../models/tourism_intro.dart';
import '../../models/common_tourism.dart';
import '../../models/tourism_repeat_info.dart';
import '../../providers/tourism_detail_provider.dart';
import '../../../../core/utils/remove_html_tags.dart';
import '../../models/tourism_intro_detail.dart';

class TourismInfoTab extends ConsumerWidget {
  const TourismInfoTab({
    required this.contentId,
    required this.contentTypeId,
    super.key,
  });

  final String contentId;
  final String contentTypeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final detail = ref.watch(
      tourismDetailProvider(contentId: contentId, contentTypeId: contentTypeId),
    );

    return AsyncValueWidget<TourismDetailData>(
      value: detail,
      loading: const Center(
        child: AppLoadingIndicator(type: AppLoadingType.circular),
      ),
      onRetry: () => ref.invalidate(
        tourismDetailProvider(
          contentId: contentId,
          contentTypeId: contentTypeId,
        ),
      ),
      dataBuilder: (data) => _buildContent(theme, data),
    );
  }

  Widget _buildContent(AppTheme theme, TourismDetailData data) {
    final common = data.common;
    final intro = data.intro;

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: theme.spacing.medium,
        right: theme.spacing.medium,
        bottom: theme.spacing.extraLarge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroImage(theme, common?.firstimage),
          SizedBox(height: theme.spacing.large),
          _buildTitle(theme, common?.title),
          if (common?.addr1 != null) _buildAddressSection(theme, common),
          if (intro?.infocenter != null && intro!.infocenter!.isNotEmpty)
            _InfoRow(
              theme: theme,
              icon: Icons.call,
              label: removeHtmlTags(intro.infocenter),
            ),
          _buildMapButtons(theme, common),
          SizedBox(height: theme.spacing.medium),
          if (common?.overview != null && common!.overview!.isNotEmpty)
            _buildOverview(theme, common.overview),
          SizedBox(height: theme.spacing.large),
          if (intro != null) _DetailInfoSection(intro: intro, theme: theme),
          if (data.introDetail != null) ...[
            SizedBox(height: theme.spacing.large),
            _buildDetailByContentType(data.introDetail!, contentTypeId, theme),
          ],
          if (data.repeatItems.isNotEmpty)
            _buildRepeatItemsSection(theme, data.repeatItems),
        ],
      ),
    );
  }

  Widget _buildHeroImage(AppTheme theme, String? imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: CustomCachedNetworkImageWidget(
        imageUrl: imageUrl ?? '',
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
        fallbackAsset: 'assets/images/place_holders/place_place_holder.png',
      ),
    );
  }

  Widget _buildTitle(AppTheme theme, String? title) {
    return Text(
      removeHtmlTags(title),
      style: theme.typo.headline4.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildAddressSection(AppTheme theme, CommonTourismItem? common) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: theme.spacing.small),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                [common?.addr1, common?.addr2]
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .join(' '),
                style: theme.typo.body1,
              ),
            ),
          ],
        ),
        SizedBox(height: theme.spacing.extraSmall),
        Text(
          '자료 제공: 한국관광공사',
          style: theme.typo.body2.copyWith(
            color: theme.color.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildMapButtons(AppTheme theme, CommonTourismItem? common) {
    if (common == null ||
        common.mapy == null ||
        common.mapx == null ||
        common.mapy!.isEmpty ||
        common.mapx!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(height: theme.spacing.medium),
        MapNavigationButtons(
          placeName: removeHtmlTags(common.title),
          latitude: double.tryParse(common.mapy ?? '') ?? 0.0,
          longitude: double.tryParse(common.mapx ?? '') ?? 0.0,
          margin: EdgeInsets.only(bottom: theme.spacing.medium),
        ),
      ],
    );
  }

  Widget _buildOverview(AppTheme theme, String? overview) {
    return Text(
      removeHtmlTags(overview),
      style: theme.typo.body1.copyWith(height: 1.5),
    );
  }

  Widget _buildRepeatItemsSection(
    AppTheme theme,
    List<TourismRepeatInfoItem> repeatItems,
  ) {
    final filteredItems = repeatItems.where(
      (item) =>
          item.infoname == null || removeHtmlTags(item.infoname) != '행사소개',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: theme.spacing.large),
        Text(
          '세부 일정',
          style: theme.typo.subtitle1.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: theme.spacing.small),
        ...filteredItems.map((item) => _buildRepeatItemCard(theme, item)),
      ],
    );
  }

  Widget _buildRepeatItemCard(AppTheme theme, TourismRepeatInfoItem item) {
    return Padding(
      padding: EdgeInsets.only(bottom: theme.spacing.small),
      child: AppCard(
        type: AppCardType.secondary,
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.subname != null && item.subname!.isNotEmpty)
                Text(
                  removeHtmlTags(item.subname),
                  style: theme.typo.subtitle1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (item.infoname != null && item.infoname!.isNotEmpty) ...[
                SizedBox(height: theme.spacing.extraSmall),
                Text(
                  removeHtmlTags(item.infoname),
                  style: theme.typo.body1.copyWith(
                    color: theme.color.textSecondary,
                  ),
                ),
              ],
              if (item.infotext != null && item.infotext!.isNotEmpty) ...[
                SizedBox(height: theme.spacing.small),
                Text(
                  removeHtmlTags(item.infotext),
                  style: theme.typo.body1.copyWith(
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.theme,
    required this.icon,
    required this.label,
  });

  final AppTheme theme;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: theme.spacing.small),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.color.textSecondary),
          SizedBox(width: theme.spacing.extraSmall),
          Expanded(child: Text(removeHtmlTags(label), style: theme.typo.body1)),
        ],
      ),
    );
  }
}

class _DetailInfoSection extends StatelessWidget {
  const _DetailInfoSection({required this.intro, required this.theme});

  final TourismIntroItem intro;
  final AppTheme theme;

  @override
  Widget build(BuildContext context) {
    final entries = <MapEntry<String, String>>[];

    void addEntry(String title, String? value) {
      if (value != null && value.trim().isNotEmpty) {
        entries.add(MapEntry(title, removeHtmlTags(value.trim())));
      }
    }

    addEntry('운영 시간', intro.usetimeculture ?? intro.usetime);
    addEntry('휴무일', intro.restdateculture ?? intro.restdate);
    addEntry('주차', intro.parkingculture ?? intro.parking);
    addEntry('이용 요금', intro.usefee);
    addEntry('체험 안내', intro.expguide);

    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '이용 안내',
          style: theme.typo.headline6.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: theme.spacing.small),
        ...entries.map(
          (entry) => Padding(
            padding: EdgeInsets.only(bottom: theme.spacing.small),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key,
                  style: theme.typo.subtitle1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: theme.spacing.extraSmall),
                Text(entry.value, style: theme.typo.body1),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// contentTypeId별 상세 정보 빌더
Widget _buildDetailByContentType(
  TourismIntroDetailDto detail,
  String contentTypeId,
  AppTheme theme,
) {
  switch (contentTypeId) {
    case '12': // 관광지
      return _buildTouristDetail(detail.tourist, theme);
    case '14': // 문화시설
      return _buildCultureDetail(detail.culture, theme);
    case '15': // 축제/행사
      return _buildFestivalDetail(detail.festival, theme);
    case '28': // 레포츠
      return _buildLeportsDetail(detail.leports, theme);
    case '39': // 음식점
      return _buildFoodDetail(detail.food, theme);
    case '38': // 쇼핑
      return _buildShoppingDetail(detail.shopping, theme);
    default:
      return const SizedBox.shrink();
  }
}

/// 관광지 상세 정보 (contentTypeId: 12)
Widget _buildTouristDetail(TourismIntroTouristDetailDto? tourist, AppTheme theme) {
  if (tourist == null) return const SizedBox.shrink();

  final entries = <MapEntry<String, String>>[];

  void addEntry(String title, String? value) {
    if (value != null && value.trim().isNotEmpty) {
      entries.add(MapEntry(title, removeHtmlTags(value.trim())));
    }
  }

  addEntry('문의 및 안내', tourist.infoCenter);
  addEntry('이용시간', tourist.useTime);
  addEntry('휴무일', tourist.restDate);
  addEntry('주차장', tourist.parking);
  addEntry('체험안내', tourist.expGuide);

  if (entries.isEmpty) return const SizedBox.shrink();

  return _buildInfoSection('관광지 정보', entries, theme);
}

/// 문화시설 상세 정보 (contentTypeId: 14)
/// 기존 "이용 안내" 섹션과 겹치므로 표시하지 않음
Widget _buildCultureDetail(TourismIntroCultureDetailDto? culture, AppTheme theme) {
  return const SizedBox.shrink();
}

/// 축제/행사 상세 정보 (contentTypeId: 15)
Widget _buildFestivalDetail(TourismIntroFestivalDetailDto? festival, AppTheme theme) {
  if (festival == null) return const SizedBox.shrink();

  final entries = <MapEntry<String, String>>[];

  void addEntry(String title, String? value) {
    if (value != null && value.trim().isNotEmpty) {
      entries.add(MapEntry(title, removeHtmlTags(value.trim())));
    }
  }

  // High Priority
  if (festival.eventStartDate != null || festival.eventEndDate != null) {
    final startDate = festival.eventStartDate ?? '';
    final endDate = festival.eventEndDate ?? '';
    if (startDate.isNotEmpty || endDate.isNotEmpty) {
      addEntry('행사기간', '$startDate ~ $endDate');
    }
  }
  addEntry('행사장소', festival.eventPlace);
  addEntry('프로그램', festival.program);
  addEntry('공연시간', festival.useTime ?? festival.playTime);
  if (festival.sponsor1 != null || festival.sponsor1Tel != null) {
    final sponsor = [festival.sponsor1, festival.sponsor1Tel]
        .where((s) => s != null && s.trim().isNotEmpty)
        .join(' / ');
    addEntry('주최자 및 연락처', sponsor);
  }
  // Medium Priority
  addEntry('행사홈페이지', festival.eventHomepage);
  addEntry('예매처', festival.bookingPlace);
  addEntry('관람가능연령', festival.ageLimit);
  addEntry('할인정보', festival.discountInfo);
  addEntry('부대행사', festival.subEvent);
  // Low Priority
  addEntry('장소소개', festival.placeInfo);

  if (entries.isEmpty) return const SizedBox.shrink();

  return _buildInfoSection('축제/행사 정보', entries, theme);
}

/// 레포츠 상세 정보 (contentTypeId: 28)
Widget _buildLeportsDetail(TourismIntroLeportsDetailDto? leports, AppTheme theme) {
  if (leports == null) return const SizedBox.shrink();

  final entries = <MapEntry<String, String>>[];

  void addEntry(String title, String? value) {
    if (value != null && value.trim().isNotEmpty) {
      entries.add(MapEntry(title, removeHtmlTags(value.trim())));
    }
  }

  // High Priority
  addEntry('문의 및 안내', leports.infoCenter);
  addEntry('이용시간', leports.useTime);
  addEntry('이용요금', leports.useFee);
  addEntry('예약안내', leports.reservation);
  addEntry('체험가능연령', leports.expAgeRange);
  // Medium Priority
  addEntry('휴무일', leports.restDate);
  addEntry('주차장', leports.parking);
  addEntry('주차요금', leports.parkingFee);
  addEntry('개장기간', leports.openPeriod);

  if (entries.isEmpty) return const SizedBox.shrink();

  return _buildInfoSection('레포츠 정보', entries, theme);
}

/// 음식점 상세 정보 (contentTypeId: 39)
Widget _buildFoodDetail(TourismIntroFoodDetailDto? food, AppTheme theme) {
  if (food == null) return const SizedBox.shrink();

  final entries = <MapEntry<String, String>>[];

  void addEntry(String title, String? value) {
    if (value != null && value.trim().isNotEmpty) {
      entries.add(MapEntry(title, removeHtmlTags(value.trim())));
    }
  }

  // High Priority
  addEntry('대표메뉴', food.firstMenu);
  addEntry('취급메뉴', food.treatMenu);
  addEntry('영업시간', food.openTime);
  addEntry('문의 및 안내', food.infoCenter);
  addEntry('휴무일', food.restDate);
  // Medium Priority
  addEntry('예약안내', food.reservation);
  addEntry('주차장', food.parking);

  if (entries.isEmpty) return const SizedBox.shrink();

  return _buildInfoSection('음식점 정보', entries, theme);
}

/// 쇼핑 상세 정보 (contentTypeId: 38)
Widget _buildShoppingDetail(TourismIntroShoppingDetailDto? shopping, AppTheme theme) {
  if (shopping == null) return const SizedBox.shrink();

  final entries = <MapEntry<String, String>>[];

  void addEntry(String title, String? value) {
    if (value != null && value.trim().isNotEmpty) {
      entries.add(MapEntry(title, removeHtmlTags(value.trim())));
    }
  }

  // High Priority
  addEntry('판매품목', shopping.saleItem);
  addEntry('영업시간', shopping.openTime);
  addEntry('문의 및 안내', shopping.infoCenter);
  addEntry('휴무일', shopping.restDate);
  addEntry('매장안내', shopping.shopGuide);
  // Medium Priority
  addEntry('주차장', shopping.parking);

  if (entries.isEmpty) return const SizedBox.shrink();

  return _buildInfoSection('쇼핑 정보', entries, theme);
}

/// 공통 정보 섹션 빌더
Widget _buildInfoSection(
  String title,
  List<MapEntry<String, String>> entries,
  AppTheme theme,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: theme.typo.headline6.copyWith(fontWeight: FontWeight.w600),
      ),
      SizedBox(height: theme.spacing.small),
      ...entries.map(
        (entry) => Padding(
          padding: EdgeInsets.only(bottom: theme.spacing.small),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.key,
                style: theme.typo.subtitle1.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: theme.spacing.extraSmall),
              Text(entry.value, style: theme.typo.body1),
            ],
          ),
        ),
      ),
    ],
  );
}
