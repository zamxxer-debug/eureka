import 'package:material_ui/material_ui.dart';

import '../app_radius.dart';
import '../app_spacing.dart';

class AppSkeletonLoader extends StatelessWidget {
  const AppSkeletonLoader({
    this.width,
    this.height = AppSpacing.x2,
    this.semanticLabel = 'Loading content',
    this.borderRadius = AppRadius.control,
    super.key,
  });

  final double? width;
  final double height;
  final String semanticLabel;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      ),
    );
  }
}
