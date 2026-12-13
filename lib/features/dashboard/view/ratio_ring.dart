import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

/// A small ring showing [ratio] percent in [color] over the tint surface.
///
/// Sits next to the "Ratio" text, which states the same number, so the
/// ring adds no information a screen reader would miss. It animates to a
/// new value unless the system asks for reduced motion, in which case it
/// is drawn at its final value.
class RatioRing extends StatelessWidget {
  /// Creates the ring for [ratio], a percent from 0 to 100.
  const RatioRing({super.key, required this.ratio, required this.color});

  /// The percent to fill. Values outside 0 to 100 are drawn clamped.
  final num ratio;

  /// The status's badge color.
  final Color color;

  /// Outer diameter of the ring.
  static const double size = 24;

  /// Width of the ring's stroke.
  static const double stroke = 5;

  /// How long the ring takes to move to a new value.
  static const Duration animation = Duration(milliseconds: 400);

  @override
  Widget build(BuildContext context) {
    final tint = Theme.of(context).extension<AppColors>()!.surfaceTint;
    final filled = ratio.clamp(0, 100).toDouble();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: PieChart(
          PieChartData(
            startDegreeOffset: -90,
            sectionsSpace: 0,
            centerSpaceRadius: size / 2 - stroke,
            sections: [
              PieChartSectionData(
                value: filled,
                color: color,
                radius: stroke,
                showTitle: false,
              ),
              PieChartSectionData(
                value: 100 - filled,
                color: tint,
                radius: stroke,
                showTitle: false,
              ),
            ],
          ),
          duration: reduceMotion ? Duration.zero : animation,
        ),
      ),
    );
  }
}
