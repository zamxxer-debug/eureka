import 'package:material_ui/material_ui.dart';

import '../app_motion.dart';
import '../app_spacing.dart';

class AppProgressRing extends StatelessWidget {
  const AppProgressRing({
    required this.value,
    required this.valueLabel,
    required this.caption,
    required this.semanticLabel,
    this.size = 128,
    this.strokeWidth = 10,
    super.key,
  });

  final double value;
  final String valueLabel;
  final String caption;
  final String semanticLabel;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final normalizedValue = value.clamp(0.0, 1.0);
    final theme = Theme.of(context);

    return Semantics(
      label: semanticLabel,
      value: '${(normalizedValue * 100).round()}%',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: normalizedValue),
            duration: AppMotion.duration(context, AppMotion.emphasized),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) => Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: size,
                  child: CircularProgressIndicator(
                    value: animatedValue,
                    strokeWidth: strokeWidth,
                    strokeCap: StrokeCap.round,
                    backgroundColor: theme.colorScheme.onSurface.withValues(
                      alpha: 0.1,
                    ),
                    color: theme.colorScheme.primary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.x2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        valueLabel,
                        style: theme.textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        caption,
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
