import 'package:flutter/material.dart';
import 'package:limbo_ui_flutter/src/components/image/limbo_network_image.dart';
import 'package:limbo_ui_flutter/src/components/misc/limbo_favorite_button.dart';
import 'package:limbo_ui_flutter/src/components/motion/limbo_pressable.dart';
import 'package:limbo_ui_flutter/src/core/limbo_colors.dart';
import 'package:limbo_ui_flutter/src/core/limbo_configuration.dart';
import 'package:limbo_ui_flutter/src/core/limbo_tokens.dart';

/// Data model for a product displayed in [LimboItemCard].
class LimboItemData {
  /// Caller-defined identity (e.g. product id) echoed back by tap callbacks.
  final Object? id;
  final bool isFavorite;
  final String storeName;
  final String productName;

  /// Local/asset image. Provide this or [imageUrl].
  final ImageProvider? image;

  /// Remote image, rendered with [LimboNetworkImage] (shimmer + fade-in).
  final String? imageUrl;
  final double price;
  final double discount; // fraction off (0.15 = 15% off); 0.0 = none
  final List<Map<String, dynamic>> colors; // {'color': Color, 'label': String}

  /// Shows the "Envío gratis" tag.
  final bool freeShipping;

  /// Shows the "Nuevo" tag.
  final bool isNew;

  const LimboItemData({
    this.id,
    this.isFavorite = false,
    required this.storeName,
    required this.productName,
    this.image,
    this.imageUrl,
    required this.price,
    this.discount = 0.0,
    this.colors = const [],
    this.freeShipping = false,
    this.isNew = false,
  }) : assert(
          image != null || imageUrl != null,
          'LimboItemData needs image or imageUrl',
        );
}

/// E-commerce product card: image with the available colours over it, name,
/// store, final price with its discount and the previous price, and shipping /
/// novelty tags.
///
/// ```dart
/// LimboItemCard(
///   item: LimboItemData(
///     storeName: 'Sfera',
///     productName: 'Polera oversize',
///     image: AssetImage('assets/images/polera.jpg'),
///     price: 89.90,
///   ),
///   onTap: () => context.push('/details'),
/// )
/// ```
class LimboItemCard extends StatelessWidget {
  final LimboItemData item;
  final VoidCallback? onTap;

  /// When set, a heart toggle is overlaid on the image.
  final VoidCallback? onFavoriteToggle;

  static const double _radius = 12.0;

  const LimboItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return LimboPressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(color: const Color(0xFFEFEFEF)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Image
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(_radius),
                      topLeft: Radius.circular(_radius),
                    ),
                    child: item.imageUrl != null
                        ? LimboNetworkImage(item.imageUrl!, cacheWidth: 600)
                        : Image(
                            image: item.image!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: const Color(0xFFF0F0F0),
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: Color(0xFFBBBBBB),
                                size: 40,
                              ),
                            ),
                          ),
                  ),
                  if (item.colors.isNotEmpty)
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: _ColorSwatches(colors: item.colors),
                    ),
                  if (onFavoriteToggle != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: LimboFavoriteButton(
                        isFavorite: item.isFavorite,
                        onToggle: onFavoriteToggle!,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: _Details(item: item),
            ),
          ],
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  final LimboItemData item;

  static const double _nameSize = 13;
  static const double _storeSize = 11;
  static const double _lineHeight = 1.25;

  const _Details({required this.item});

  @override
  Widget build(BuildContext context) {
    final hasTags = item.freeShipping || item.isNew;
    final scaler = MediaQuery.textScalerOf(context);
    // Room for a one-line name, the previous price and the tags row, so
    // neighbouring cards stay aligned whether they have them or not.
    final minHeight = _lineHeight *
            (scaler.scale(_nameSize) +
                scaler.scale(_storeSize) +
                scaler.scale(_Price.size) +
                scaler.scale(_OldPrice.size) +
                scaler.scale(_Tag.size)) +
        _Tag.verticalPadding * 2 +
        12;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.productName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: LimboConfiguration().textStyle(TextStyle(
              fontSize: _nameSize,
              height: _lineHeight,
              fontWeight: FontWeight.w500,
              color: LimboColors.black,
            )),
          ),
          if (item.storeName.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              item.storeName.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LimboConfiguration().textStyle(TextStyle(
                fontSize: _storeSize,
                height: _lineHeight,
                fontWeight: FontWeight.w700,
                color: LimboColors.black,
              )),
            ),
          ],
          const SizedBox(height: 4),
          Row(
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: _Price(price: item.price * (1 - item.discount)),
                ),
              ),
              if (item.discount > 0) ...[
                const SizedBox(width: 8),
                _Tag(
                  label: '${(item.discount * 100).round()}% OFF',
                  color: Colors.white,
                  background: LimboColors.primary,
                ),
              ],
            ],
          ),
          if (item.discount > 0) _OldPrice(price: item.price),
          if (hasTags) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (item.freeShipping)
                  const _Tag(
                    label: 'Envío gratis',
                    color: Color(0xFF12813A),
                    background: Color(0xFFD3F8DF),
                  ),
                if (item.isNew)
                  const _Tag(
                    label: 'Nuevo',
                    color: Color(0xFF333333),
                    background: Color(0xFFE6E7EB),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  final Color background;

  static const double size = 11;
  static const double verticalPadding = 2;

  const _Tag({
    required this.label,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: LimboConfiguration().textStyle(TextStyle(
          fontSize: size,
          height: _Details._lineHeight,
          fontWeight: FontWeight.w600,
          color: color,
        )),
      ),
    );
  }
}

/// Final price with small cents: S/ 139.90.
class _Price extends StatelessWidget {
  final double price;

  static const double size = 17;

  const _Price({required this.price});

  @override
  Widget build(BuildContext context) {
    final parts = price.toStringAsFixed(2).split('.');
    return Text.rich(
      TextSpan(
        text: 'S/ ${parts[0]}',
        children: [
          TextSpan(text: '.${parts[1]}', style: const TextStyle(fontSize: 12)),
        ],
      ),
      maxLines: 1,
      style: LimboConfiguration().textStyle(TextStyle(
        fontSize: size,
        height: _Details._lineHeight,
        fontWeight: FontWeight.w700,
        color: LimboColors.black,
      )),
    );
  }
}

/// Price before the discount, struck through.
class _OldPrice extends StatelessWidget {
  final double price;

  static const double size = 12;

  const _OldPrice({required this.price});

  @override
  Widget build(BuildContext context) {
    final text = 'S/ ${price.toStringAsFixed(2)}';
    return Text(
      text,
      maxLines: 1,
      semanticsLabel: 'Antes $text',
      style: LimboConfiguration().textStyle(TextStyle(
        fontSize: size,
        height: _Details._lineHeight,
        fontWeight: FontWeight.w400,
        color: LimboColors.textSecondary,
        decoration: TextDecoration.lineThrough,
        decorationColor: LimboColors.textSecondary,
      )),
    );
  }
}

/// Read-only swatches listing the colours a product comes in, stacked over the
/// image. With more than three, the total goes on top of the first two. They
/// are informative only: picking a colour happens on the product page.
class _ColorSwatches extends StatelessWidget {
  final List<Map<String, dynamic>> colors;

  static const int _maxVisible = 3;

  const _ColorSwatches({required this.colors});

  @override
  Widget build(BuildContext context) {
    final overflows = colors.length > _maxVisible;
    final visible = colors.take(overflows ? _maxVisible - 1 : _maxVisible);

    return Semantics(
      label: 'Colores: ${colors.map((c) => c['label']).join(', ')}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(LimboTokens.rPill),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              if (overflows)
                Text(
                  '${colors.length}',
                  style: LimboConfiguration().textStyle(const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  )),
                ),
              for (final c in visible)
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c['color'] as Color,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
