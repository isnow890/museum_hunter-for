import 'package:flutter/material.dart';

import '../../../../core/ui/widgets/common_tab_bar.dart';
import 'details_constants.dart';
import '../../../../gen/assets.gen.dart';

class TabHelper {
  static const int blogTabIndex = 1;

  static bool isLibrary(int placeType) {
    return placeType == DetailsConstants.libraryPlaceType;
  }

  static List<Widget> buildTabs(bool isLibrary) {
    return [
      const CommonTab(text: '정보', height: DetailsConstants.tabHeight),
      const CommonTab(text: '블로그', height: DetailsConstants.tabHeight),
      if (!isLibrary)
        Tab(
          height: DetailsConstants.tabHeight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Assets.images.states.aiImage.image(width: 16, height: 16),
              const Text('AI 분석', textScaler: TextScaler.noScaling),
            ],
          ),
        ),
      const CommonTab(text: '주변', height: DetailsConstants.tabHeight),
    ];
  }

  static int getValidInitialIndex(
    int requestedIndex,
    int tabLength,
    bool isLibrary,
  ) {
    int initialIndex = requestedIndex;

    if (isLibrary && initialIndex == 1) {
      initialIndex = 0;
    }

    if (initialIndex >= tabLength) {
      initialIndex = tabLength - 1;
    }

    return initialIndex;
  }
}
