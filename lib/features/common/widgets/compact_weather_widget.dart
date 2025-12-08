import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../data/models/weather_models.dart';
import '../providers/weather_provider.dart';

/// 장소 상세화면용 간결한 날씨 위젯
///
/// 깔끔한 디자인으로 현재 날씨와 시간별 예보 표시
/// - 지역구 정보 표시
/// - 현재 온도 + 날씨 이모지
/// - 시간별 예보 24시간 (가로 스크롤, 자정 넘어서도 표시)
class CompactWeatherWidget extends ConsumerWidget {
  const CompactWeatherWidget({
    required this.latitude,
    required this.longitude,
    this.shortAddress,
    super.key,
  });

  final double latitude;
  final double longitude;
  final String? shortAddress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final weatherAsync = ref.watch(
      currentWeatherProvider(latitude: latitude, longitude: longitude),
    );

    return weatherAsync.when(
      data: (weather) => _buildWeatherContent(theme, weather),
      loading: () => _buildLoadingState(theme),
      error: (error, _) => const SizedBox.shrink(), // 에러 시 숨김
    );
  }

  /// 날씨 정보 콘텐츠 빌드
  Widget _buildWeatherContent(AppTheme theme, WeatherResponse weather) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 헤더: 현재 날씨
        Text(
          '날씨',
          style: theme.typo.headline6.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: theme.spacing.small),
        // 깔끔한 디자인으로 날씨 정보 표시
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(theme.spacing.medium),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: theme.color.hintBackground,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 지역구와 현재 온도
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 지역구 (왼쪽)
                  if (shortAddress != null && shortAddress!.isNotEmpty)
                    Text(
                      shortAddress!,
                      style: theme.typo.body1.copyWith(
                        color: theme.color.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  // 온도와 이모지 (오른쪽)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (weather.weatherEmoji.isNotEmpty)
                        Text(
                          weather.weatherEmoji,
                          style: const TextStyle(fontSize: 28),
                        ),
                      SizedBox(width: theme.spacing.small),
                      Text(
                        '${weather.temperature.toStringAsFixed(1)}°C',
                        style: theme.typo.headline4.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.color.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: theme.spacing.medium),
              // 시간별 예보
              SizedBox(
                height: 90,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: weather.hourlyForecasts.length,
                  separatorBuilder: (context, index) =>
                      SizedBox(width: theme.spacing.small),
                  itemBuilder: (context, index) {
                    final forecast = weather.hourlyForecasts[index];
                    final hour = forecast.forecastTime.hour;
                    return _buildForecastItem(
                      theme,
                      hour: hour,
                      emoji: forecast.weatherEmoji,
                      temperature: forecast.temperature,
                    );
                  },
                ),
              ),
              SizedBox(height: theme.spacing.medium),
              // 조회 시간
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  DateFormat(
                    'yyyy/MM/dd HH:mm 기준',
                    'ko_KR',
                  ).format(weather.observationTime.toLocal()),
                  style: theme.typo.body2.copyWith(
                    color: theme.color.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 시간별 예보 아이템 빌드
  Widget _buildForecastItem(
    AppTheme theme, {
    required int hour,
    required String emoji,
    required double temperature,
  }) {
    return Container(
      width: 48,
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.extraSmall,
        vertical: theme.spacing.extraSmall,
      ),
      decoration: BoxDecoration(
        color: theme.color.onSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 시간
            Text(
              '${hour}시',
              style: theme.typo.body2.copyWith(
                color: theme.color.textSecondary,
                fontWeight: FontWeight.w500,
                fontSize: 10,
              ),
            ),
            SizedBox(height: theme.spacing.extraSmall / 2),
            // 날씨 이모지
            Text(emoji, style: const TextStyle(fontSize: 16)),
            SizedBox(height: theme.spacing.extraSmall / 2),
            // 온도
            Text(
              '${temperature.toStringAsFixed(0)}°',
              style: theme.typo.body2.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 로딩 상태 UI
  Widget _buildLoadingState(AppTheme theme) {
    return AppSkeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 제목 스켈레톤
          Text(
            '날씨 정보',
            style: theme.typo.subtitle1.copyWith(
              color: theme.color.hintBackground,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: theme.spacing.small),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(theme.spacing.medium),
            decoration: BoxDecoration(
              color: theme.color.hintBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 주소 스켈레톤
                    if (shortAddress != null && shortAddress!.isNotEmpty)
                      Text(
                        shortAddress!,
                        style: theme.typo.body2.copyWith(
                          color: theme.color.hintBackground,
                        ),
                      ),
                    // 온도 스켈레톤
                    Row(
                      children: [
                        Icon(
                          Icons.wb_sunny,
                          size: 28,
                          color: theme.color.hintBackground,
                        ),
                        SizedBox(width: theme.spacing.small),
                        Text(
                          '20°C',
                          style: theme.typo.headline5.copyWith(
                            color: theme.color.hintBackground,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: theme.spacing.medium),
                // 시간별 날씨 스켈레톤
                SizedBox(
                  height: 70,
                  child: Row(
                    children: List.generate(
                      4,
                      (index) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: index < 3 ? theme.spacing.small : 0,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${index * 3}시',
                                  style: theme.typo.body2.copyWith(
                                    color: theme.color.hintBackground,
                                  ),
                                ),
                                SizedBox(height: theme.spacing.xSmall),
                                Icon(
                                  Icons.cloud,
                                  size: 24,
                                  color: theme.color.hintBackground,
                                ),
                                SizedBox(height: theme.spacing.xSmall),
                                Text(
                                  '18°',
                                  style: theme.typo.body2.copyWith(
                                    color: theme.color.hintBackground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
