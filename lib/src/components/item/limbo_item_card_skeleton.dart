import 'package:flutter/material.dart';
import 'package:limbo_ui_flutter/src/components/feedback/limbo_skeleton.dart';
import 'package:limbo_ui_flutter/src/core/limbo_colors.dart';
import 'package:limbo_ui_flutter/src/core/limbo_tokens.dart';

/// Ghost of a `LimboItemCard`: photo, name, store and price shimmering in the
/// places they will take. Fills the size given by its parent.
class LimboItemCardSkeleton extends StatelessWidget {
  const LimboItemCardSkeleton({super.key});

  static const double _radius = 12;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: LimboColors.white,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: LimboTokens.hairline),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: LimboSkeleton(height: double.infinity, radius: 0)),
          Padding(
            padding: EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LimboSkeleton(height: 13, radius: 4),
                SizedBox(height: 6),
                LimboSkeleton(width: 72, height: 11, radius: 4),
                SizedBox(height: 10),
                LimboSkeleton(width: 96, height: 18, radius: 4),
                SizedBox(height: 10),
                LimboSkeleton(width: 64, height: 14, radius: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
