import 'package:flutter/material.dart';

/// SliverPersistentHeader용 공통 Delegate
/// TabBar와 같은 위젯을 고정된 높이로 표시하기 위해 사용
class CommonSliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  CommonSliverAppBarDelegate(this.child, this.backgroundColor);

  final Widget child;
  final Color backgroundColor;

  @override
  double get minExtent => child is PreferredSizeWidget
      ? (child as PreferredSizeWidget).preferredSize.height
      : 48.0;

  @override
  double get maxExtent => child is PreferredSizeWidget
      ? (child as PreferredSizeWidget).preferredSize.height
      : 48.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: backgroundColor, child: child);
  }

  @override
  bool shouldRebuild(CommonSliverAppBarDelegate oldDelegate) {
    return false;
  }
}
