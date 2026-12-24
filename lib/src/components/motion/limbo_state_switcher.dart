import 'package:flutter/material.dart';
import 'package:limbo_ui_flutter/src/core/limbo_tokens.dart';

/// Cross-fades between the states of an area that fills its parent (loading,
/// content, empty, error), so skeletons dissolve into the content.
///
/// The fade runs when [state] changes; updates within a state are immediate.
///
/// ```dart
/// LimboStateSwitcher(
///   state: products.isLoading,
///   child: products.isLoading ? const Skeleton() : Content(products),
/// )
/// ```
class LimboStateSwitcher extends StatelessWidget {
  final Object state;
  final Widget child;

  const LimboStateSwitcher({
    super.key,
    required this.state,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: LimboTokens.base,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [
          // The state on its way out must not take taps. Both are wrapped, and
          // keyed, so it keeps its scroll position and animations meanwhile.
          for (final child in [...previous, if (current != null) current])
            IgnorePointer(
              key: child.key,
              ignoring: !identical(child, current),
              child: child,
            ),
        ],
      ),
      child: KeyedSubtree(key: ValueKey(state), child: child),
    );
  }
}
