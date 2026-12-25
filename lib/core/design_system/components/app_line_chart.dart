import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../app_spacing.dart';

class AppLineChart extends StatelessWidget {
  const AppLineChart({
    required this.points,
    required this.semanticLabel,
    this.height = 176,
    super.key,
  });

  final List<FlSpot> points;
  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: semanticLabel,
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.x1,
              right: AppSpacing.x1,
            ),
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 100,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 25,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: points,
                    isCurved: true,
                    color: theme.colorScheme.primary,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    ),
                  ),
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        ),
      ),
    );
  }
}
