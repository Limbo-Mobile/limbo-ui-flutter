import 'package:flutter/material.dart';
import 'package:limbo_ui_flutter/src/components/feedback/limbo_skeleton.dart';
import 'package:limbo_ui_flutter/src/components/item/limbo_item_card.dart';
import 'package:limbo_ui_flutter/src/core/limbo_tokens.dart';

/// A configurable grid of [LimboItemCard] widgets.
///
/// All layout parameters have sensible defaults but can be overridden.
///
/// ```dart
/// LimboItemsGrid(
///   items: myItems,
///   onItemTap: (item) => context.push('/details', extra: item),
///   crossAxisCount: 2,
///   itemHeight: 290,
/// )
/// ```
class LimboItemsGrid extends StatelessWidget {
  final List<LimboItemData> items;
  final void Function(LimboItemData item)? onItemTap;

  /// When set, every card shows a heart toggle that reports its item here.
  final void Function(LimboItemData item)? onFavoriteToggle;
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final double itemHeight;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics? physics;

  /// Skeleton cards appended after the items, e.g. while more are loading.
  final int placeholderCount;

  static const double defaultItemHeight = 290;
  static const double defaultSpacing = 8;

  const LimboItemsGrid({
    super.key,
    required this.items,
    this.onItemTap,
    this.onFavoriteToggle,
    this.crossAxisCount = 2,
    this.mainAxisSpacing = defaultSpacing,
    this.crossAxisSpacing = defaultSpacing,
    this.itemHeight = defaultItemHeight,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
    this.physics,
    this.placeholderCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: physics,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: mainAxisSpacing,
        crossAxisSpacing: crossAxisSpacing,
        mainAxisExtent: itemHeight,
      ),
      itemCount: items.length + placeholderCount,
      padding: padding,
      itemBuilder: (context, index) {
        if (index >= items.length) {
          return LimboSkeleton(height: itemHeight, radius: LimboTokens.rMedium);
        }
        return LimboItemCard(
          item: items[index],
          onTap: () => onItemTap?.call(items[index]),
          onFavoriteToggle: onFavoriteToggle == null
              ? null
              : () => onFavoriteToggle!(items[index]),
        );
      },
    );
  }
}
