import 'package:flutter/material.dart';
import 'package:limbo_ui_flutter/src/core/limbo_tokens.dart';

/// Fades and slides its child in once, after an optional [delay]. Pass
/// `delay: LimboReveal.stagger(index)` to cascade list items.
///
/// With [animate] off, or when the system asks for reduced motion, the child
/// shows at once.
class LimboReveal extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Offset offset;

  /// Read once, when the widget first appears.
  final bool animate;

  const LimboReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.06),
    this.animate = true,
  });

  /// Delay for the [index]-th item of a cascade (capped so long lists stay snappy).
  static Duration stagger(int index) =>
      Duration(milliseconds: 50 * (index > 8 ? 8 : index));

  @override
  State<LimboReveal> createState() => _LimboRevealState();
}

class _LimboRevealState extends State<LimboReveal>
    with SingleTickerProviderStateMixin {
  // The delay is part of the animation, so nothing outlives the widget.
  late final Duration _total = widget.delay + LimboTokens.slow;
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _total);
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMicroseconds / _total.inMicroseconds,
      1,
      curve: LimboTokens.emphasized,
    ),
  );
  late final Animation<Offset> _position =
      Tween<Offset>(begin: widget.offset, end: Offset.zero).animate(_curve);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.animate && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(position: _position, child: widget.child),
    );
  }
}
