import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:limbo_ui_flutter/src/components/image/limbo_network_image.dart';
import 'package:limbo_ui_flutter/src/components/motion/limbo_pressable.dart';
import 'package:limbo_ui_flutter/src/core/limbo_colors.dart';
import 'package:limbo_ui_flutter/src/core/limbo_configuration.dart';
import 'package:limbo_ui_flutter/src/core/limbo_tokens.dart';

/// Category tile for cutout photos (transparent background): the whole photo
/// sits directly on the page, with the [label] centered below. When the photo
/// is missing or fails, the label's initial is shown on a soft square.
///
/// [selected] puts a brand-tinted square behind the photo and highlights the
/// label. For photos with a background use `LimboCategoryCircle`.
///
/// ```dart
/// LimboCategoryTile(
///   label: 'Camisas',
///   imageUrl: 'https://...',
///   width: 80,
///   onTap: () => context.push('/products'),
/// )
/// ```
class LimboCategoryTile extends StatelessWidget {
  final String label;
  final String? imageUrl;
  final bool selected;
  final VoidCallback? onTap;

  /// Width of the tile; the photo area is a square of this size.
  final double width;

  const LimboCategoryTile({
    super.key,
    required this.label,
    this.imageUrl,
    this.selected = false,
    this.onTap,
    this.width = 80,
  });

  /// A single word shrinks to fit instead of breaking in the middle.
  Widget _label(BuildContext context) {
    final isOneWord = !label.trim().contains(' ');
    final text = Text(
      label,
      maxLines: isOneWord ? 1 : 2,
      overflow: isOneWord ? null : TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      // Past this, a long word no longer fits the narrow tile.
      textScaler:
          MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.25),
      style: LimboConfiguration().textStyle(TextStyle(
        fontSize: 12,
        height: 1.25,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? LimboColors.primary : LimboColors.textPrimary,
      )),
    );
    return isOneWord ? FittedBox(fit: BoxFit.scaleDown, child: text) : text;
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(LimboTokens.s16);

    final fallback = DecoratedBox(
          decoration: BoxDecoration(
            color: LimboColors.backgroundObject,
            borderRadius: radius,
          ),
          child: Center(
            child: Text(
              label.trim().isEmpty ? '' : label.trim()[0].toUpperCase(),
              style: LimboConfiguration().textStyle(TextStyle(
                fontSize: width * 0.34,
                fontWeight: FontWeight.w700,
                color: LimboColors.darkerText,
              )),
            ),
          ),
        );

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: LimboPressable(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: LimboTokens.base,
                width: width,
                height: width,
                padding: const EdgeInsets.all(LimboTokens.s4),
                decoration: BoxDecoration(
                  color: LimboColors.primary
                      .withValues(alpha: selected ? 0.14 : 0),
                  borderRadius: radius,
                ),
                child: LimboNetworkImage(
                  imageUrl ?? '',
                  fit: BoxFit.contain,
                  width: width,
                  height: width,
                  borderRadius: LimboTokens.s12,
                  cacheWidth: (width * 3).round(),
                  fallback: fallback,
                ),
              ),
              const SizedBox(height: LimboTokens.s8),
              _label(context),
            ],
          ),
        ),
      ),
    );
  }
}
