import 'package:material_ui/material_ui.dart';

import '../app_spacing.dart';

class AppStatTile extends StatelessWidget {
  const AppStatTile({
    required this.label,
    required this.value,
    this.detail,
    this.icon,
    this.accentColor,
    super.key,
  });

  final String label;
  final String value;
  final String? detail;
  final IconData? icon;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highlight = accentColor ?? theme.colorScheme.secondary;

    return Semantics(
      container: true,
      label: '$label, $value${detail == null ? '' : ', $detail'}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, color: highlight, size: AppSpacing.x2),
              const SizedBox(height: AppSpacing.x1),
            ],
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(color: highlight),
            ),
            const SizedBox(height: AppSpacing.x1),
            Text(label, style: theme.textTheme.bodyMedium),
            if (detail != null) ...[
              const SizedBox(height: AppSpacing.x1),
              Text(
                detail!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
