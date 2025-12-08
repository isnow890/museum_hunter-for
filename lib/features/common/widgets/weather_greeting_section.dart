import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/services/location/my_location_notifier_provider.dart';
import '../../finder/providers/selected_region_notifier_provider.dart';
import '../../../core/theme/foundation/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/ui/skeletons/app_skeletonizer.dart';
import '../data/models/weather_models.dart';
import '../providers/weather_provider.dart';

/// 날씨 기반 인사말 섹션
///
/// 날씨 정보를 가져와서 표시합니다.
/// - 배경: 날씨 이미지 URL (계절, 시간대, 날씨 조건에 따라)
/// - 인사말: 시간대별 인사말 (새벽/아침/오후/저녁/밤)
/// - 격려 메시지: 부모를 위한 격려 메시지
/// - 날씨 정보: 온도 + 날씨 이모지
///
/// [latitude]와 [longitude]를 제공하면 해당 위치의 날씨를 표시하고,
/// 제공하지 않으면 사용자의 현재 위치를 사용합니다.
class WeatherGreetingSection extends ConsumerWidget {
  const WeatherGreetingSection({this.latitude, this.longitude, super.key});

  /// 위도 (선택적, 없으면 현재 위치 사용)
  final double? latitude;

  /// 경도 (선택적, 없으면 현재 위치 사용)
  final double? longitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);

    // 파라미터로 위도/경도가 제공된 경우
    if (latitude != null && longitude != null) {
      final weatherAsync = ref.watch(
        currentWeatherProvider(latitude: latitude!, longitude: longitude!),
      );

      return weatherAsync.when(
        data: (weather) => _buildWeatherContent(theme, weather),
        loading: () => _buildLoadingState(theme),
        error: (error, _) {
          debugPrint('❌ 날씨 정보 로드 실패: $error');
          return _buildErrorState(theme);
        },
      );
    }

    // 파라미터가 없으면 선택된 지역 사용 (GPS 또는 수동 선택)
    final regionState = ref.watch(selectedRegionNotifierProvider);
    final locationState = ref.watch(myLocationNotifierProvider);

    return regionState.when(
      data: (region) {
        return locationState.when(
          data: (location) {
            // 선택된 지역의 좌표 사용, null이면 GPS 좌표로 폴백
            final rawLatitude = region.latitude ?? location.position.latitude;
            final rawLongitude =
                region.longitude ?? location.position.longitude;

            // 소수점 4자리로 반올림하여 미세한 GPS 변화로 인한 불필요한 API 호출 방지
            // (소수점 4자리 = 약 11m 정확도, 날씨 조회에 충분함)
            final latitude = double.parse(rawLatitude.toStringAsFixed(4));
            final longitude = double.parse(rawLongitude.toStringAsFixed(4));

            final weatherAsync = ref.watch(
              currentWeatherProvider(latitude: latitude, longitude: longitude),
            );

            return weatherAsync.when(
              data: (weather) => _buildWeatherContent(theme, weather),
              loading: () => _buildLoadingState(theme),
              error: (error, _) {
                debugPrint('❌ 날씨 정보 로드 실패: $error');
                return _buildErrorState(theme);
              },
            );
          },
          loading: () => _buildLoadingState(theme),
          error: (_, __) => _buildErrorState(theme),
        );
      },
      loading: () => _buildLoadingState(theme),
      error: (_, __) => _buildErrorState(theme),
    );
  }

  /// 날씨 정보 콘텐츠 빌드
  Widget _buildWeatherContent(AppTheme theme, WeatherResponse weather) {
    // 날씨 이미지 URL이 있으면 네트워크 이미지, 없으면 fallback
    final hasWeatherImage = weather.weatherImageUrl.isNotEmpty;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 250),
        decoration: BoxDecoration(
          // 날씨 이미지를 배경으로 사용
          color: hasWeatherImage
              ? null
              : theme.color.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.color.primary.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // 배경 이미지 (날씨 이미지 URL이 있는 경우)
            if (hasWeatherImage)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: weather.weatherImageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: theme.color.primary.withValues(alpha: 0.1),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: theme.color.primary.withValues(alpha: 0.1),
                    ),
                  ),
                ),
              ),
            // 그라데이션 오버레이 (가독성 향상)
            if (hasWeatherImage)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.3),
                        Colors.black.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                ),
              ),
            // 텍스트 콘텐츠 (Stack의 크기를 결정하도록 Positioned 제거)
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 위치 (좌) + 현재 온도/이모지 (우)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // 위치 정보
                      Flexible(
                        child: Text(
                          '${weather.regionName} ${weather.districtName}',
                          style: theme.typo.body2.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w500,
                          ),
                          textScaler: TextScaler.noScaling,
                        ),
                      ),
                      // 현재 온도 + 이모지
                      Row(
                        children: [
                          Text(
                            weather.weatherEmoji.isNotEmpty
                                ? weather.weatherEmoji
                                : '☁️',
                            style: const TextStyle(
                              fontSize: 32,
                              fontFamilyFallback: [
                                'Apple Color Emoji',
                                'Noto Color Emoji',
                              ],
                            ),
                            textScaler: TextScaler.noScaling,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${weather.temperature.toStringAsFixed(1)}°C',
                            style: theme.typo.headline4.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textScaler: TextScaler.noScaling,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // 인사말
                  if (weather.greeting.isNotEmpty)
                    Text(
                      weather.greeting,
                      style: theme.typo.headline4.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.bold,
                      ),
                      textScaler: TextScaler.noScaling,
                    ),
                  const SizedBox(height: 25),
                  SizedBox(
                    height: 90,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: weather.hourlyForecasts.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(width: theme.spacing.medium),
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
                  const SizedBox(height: 20), // 하단 여백 추가 (조회 시간 공간 확보)
                ],
              ),
            ),
            // 조회 시간 (하단 오른쪽 고정)
            Positioned(
              right: 20,
              bottom: 8,
              child: Text(
                DateFormat(
                  'yyyy/MM/dd HH:mm 기준',
                  'ko_KR',
                ).format(weather.observationTime.toLocal()),
                style: theme.typo.body2.copyWith(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 10,
                ),
                textScaler: TextScaler.noScaling,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 시간별 예보 아이템 빌드
  Widget _buildForecastItem(
    AppTheme theme, {
    required int hour,
    required String emoji,
    required double temperature,
  }) {
    // 이모지가 비어있을 경우 fallback 아이콘 사용
    final displayEmoji = emoji.isNotEmpty ? emoji : '☁️';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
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
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: FontWeight.w500,
              ),
              textScaler: TextScaler.noScaling,
            ),
            const SizedBox(height: 3),
            // 날씨 이모지
            Text(
              displayEmoji,
              style: const TextStyle(
                fontSize: 24,
                fontFamilyFallback: ['Apple Color Emoji', 'Noto Color Emoji'],
              ),
              textScaler: TextScaler.noScaling,
            ),
            const SizedBox(height: 3),
            // 온도
            Text(
              '${temperature.toStringAsFixed(0)}°',
              style: theme.typo.body2.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textScaler: TextScaler.noScaling,
            ),
          ],
        ),
      ),
    );
  }

  /// 로딩 상태 UI
  Widget _buildLoadingState(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.large),
      child: AppSkeletonizer(
        enabled: true,
        child: Container(
          width: double.infinity,
          height: 250,
          padding: EdgeInsets.all(theme.spacing.large),
          decoration: BoxDecoration(
            color: theme.color.hintBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.wb_sunny,
                    size: 48,
                    color: theme.color.hintBackground,
                  ),
                  SizedBox(width: theme.spacing.medium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '날씨 정보 로딩 중',
                          style: theme.typo.headline5.copyWith(
                            color: theme.color.hintBackground,
                            fontWeight: FontWeight.bold,
                          ),
                          textScaler: TextScaler.noScaling,
                        ),
                        SizedBox(height: theme.spacing.small),
                        Text(
                          '현재 위치의 날씨를 확인하고 있습니다',
                          style: theme.typo.body2.copyWith(
                            color: theme.color.hintBackground,
                          ),
                          textScaler: TextScaler.noScaling,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                '오늘 하루도 아이와 함께 즐거운 시간 보내세요!',
                style: theme.typo.subtitle1.copyWith(
                  color: theme.color.hintBackground,
                  fontWeight: FontWeight.bold,
                ),
                textScaler: TextScaler.noScaling,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 에러 상태 UI (날씨 정보를 불러오지 못한 경우 기본 메시지 표시)
  Widget _buildErrorState(AppTheme theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.medium),
      child: Container(
        width: double.infinity,
        height: 200,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.color.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.color.primary.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Text(
              '아이와 함께하는 소중한 시간',
              style: theme.typo.subtitle2.copyWith(
                color: theme.color.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              textScaler: TextScaler.noScaling,
            ),
          ],
        ),
      ),
    );
  }
}
