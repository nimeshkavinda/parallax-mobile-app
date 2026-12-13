import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_radii.dart';

/// A placeholder sized by its parent or by explicit dimensions.
class SkeletonBlock extends StatelessWidget {
  /// Creates a rounded block or a circular badge.
  const SkeletonBlock({
    super.key,
    this.width,
    this.height,
    this.circle = false,
    this.radius = AppRadii.sm,
  });

  /// Width in logical pixels.
  final double? width;

  /// Height in logical pixels.
  final double? height;

  /// Whether to draw a circular badge.
  final bool circle;

  /// Corner radius for rectangular blocks.
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = Color.alphaBlend(
      scheme.onSurfaceVariant.withValues(alpha: 0.24),
      scheme.surface,
    );
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : radius,
      ),
    );
  }
}
