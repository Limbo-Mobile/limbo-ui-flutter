import 'package:flutter/material.dart';
import 'package:limbo_ui_flutter/src/components/item/limbo_item_card.dart';
import 'package:limbo_ui_flutter/src/components/item/limbo_item_card_skeleton.dart';
import 'package:limbo_ui_flutter/src/components/motion/limbo_reveal.dart';

/// A configurable grid of [LimboItemCard] widgets.
///
/// The first cards cascade in when the grid appears; the ones reached by
/// scrolling show at once.
///
/// All layout parameters have sensible defaults but can be overridden.
///
/// ```dart
/// LimboItemsGrid(
///   items: myItems,
///   onItemTap: (item) => context.push('/details', extra: item),
///   crossAxisCount: 2,
///   itemHeight: 306,
/// )
/// ```
class LimboItemsGrid extends StatefulWidget {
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

  static const double defaultItemHeight = 306;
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
  State<LimboItemsGrid> createState() => _LimboItemsGridState();
}

class _LimboItemsGridState extends State<LimboItemsGrid> {
  /// Cards on screen when the grid opens.
  static const int _cascade = 6;

  final Set<int> _shown = {};

  @override
  Widget build(BuildContext context) {
    final items = widget.items;

    return GridView.builder(
      physics: widget.physics,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        mainAxisSpacing: widget.mainAxisSpacing,
        crossAxisSpacing: widget.crossAxisSpacing,
        mainAxisExtent: widget.itemHeight,
      ),
      itemCount: items.length + widget.placeholderCount,
      padding: widget.padding,
      itemBuilder: (context, index) {
        if (index >= items.length) return const LimboItemCardSkeleton();
        return LimboReveal(
          // Once per position, so scrolling back up does not replay it.
          animate: index < _cascade && _shown.add(index),
          delay: LimboReveal.stagger(index),
          child: LimboItemCard(
            item: items[index],
            onTap: () => widget.onItemTap?.call(items[index]),
            onFavoriteToggle: widget.onFavoriteToggle == null
                ? null
                : () => widget.onFavoriteToggle!(items[index]),
          ),
        );
      },
    );
  }
}
