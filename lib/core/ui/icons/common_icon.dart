import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/theme_provider.dart';

class CommonIcon extends ConsumerWidget {
  const CommonIcon({super.key, required this.iconName, this.color, this.size});

  final String iconName;
  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeServiceProvider);
    final iconColor = color ?? theme.color.textPrimary;
    final iconSize = size ?? 24.0;

    // 먼저 SVG 아이콘으로 로드 시도
    if (_isSvgIcon(iconName)) {
      return SvgPicture.asset(
        'assets/icons/features/${_mapNameToSvg(iconName)}.svg',
        width: iconSize,
        height: iconSize,
        colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
      );
    }

    // Material 아이콘 사용 (search는 폴백을 사용하지 않음)
    return Icon(_getIconData(iconName), color: iconColor, size: iconSize);
  }

  bool _isSvgIcon(String iconName) {
    // 현재 프로젝트에서 사용하는 SVG 아이콘들
    // 새로운 SVG 아이콘이 추가되면 여기에 이름만 추가하면 됩니다
    final svgIcons = [
      'noti2',
      'trash',
      'home',
      'home_filled',
      'map',
      'map_filled',
      'book_finder',
      'book_finder_fill',
      'finder', // 검색 아이콘(교체용)
      'search', // search 별칭 지원
      'favorite', // 즐겨찾기
      'favorite_border', // 즐겨찾기 테두리
      'bookmark', // 북마크
      'bookmark_filled', // 채워진 북마크
      // 다른 SVG 아이콘들을 여기에 추가하세요
    ];

    return svgIcons.contains(iconName);
  }

  // 일부 이름을 실제 파일명으로 매핑
  String _mapNameToSvg(String iconName) {
    switch (iconName) {
      case 'search':
        return 'finder';
      default:
        return iconName;
    }
  }

  IconData _getIconData(String iconName) {
    // 아이콘 이름에 따라 적절한 IconData를 반환
    switch (iconName) {
      case 'filter':
        return Icons.filter_list;
      case 'notification':
        return Icons.notifications;
      case 'favorite':
        return Icons.favorite;
      case 'favorite_border':
        return Icons.favorite_border;
      case 'bookmark':
        return Icons.bookmark;
      case 'bookmark_filled':
        return Icons.bookmark;
      case 'location':
        return Icons.location_on;
      case 'menu':
        return Icons.menu;
      case 'close':
        return Icons.close;
      case 'arrow_back':
        return Icons.arrow_back;
      case 'arrow_forward':
        return Icons.arrow_forward;
      case 'more_vert':
        return Icons.more_vert;
      case 'settings':
        return Icons.settings;
      default:
        return Icons.help_outline; // 기본 아이콘
    }
  }
}
