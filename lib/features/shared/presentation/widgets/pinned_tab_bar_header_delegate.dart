import 'package:material_ui/material_ui.dart';

/// Reusable [SliverPersistentHeaderDelegate] that pins a [TabBar] inside an
/// opaque [Material] surface so scrolled content beneath never bleeds through.
class PinnedTabBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color backgroundColor;
  final Object? rebuildKey;

  const PinnedTabBarHeaderDelegate({
    required this.tabBar,
    required this.backgroundColor,
    this.rebuildKey,
  });

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(color: backgroundColor, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant PinnedTabBarHeaderDelegate oldDelegate) {
    return backgroundColor != oldDelegate.backgroundColor ||
        rebuildKey != oldDelegate.rebuildKey ||
        tabBar != oldDelegate.tabBar;
  }
}
