import 'package:material_ui/material_ui.dart';

import '../app_radius.dart';
import '../app_spacing.dart';

enum AppButtonVariant { primary, secondary, tertiary, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expanded = false,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expanded;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonStyle = switch (variant) {
      AppButtonVariant.primary => null,
      AppButtonVariant.secondary => OutlinedButton.styleFrom(
        foregroundColor: theme.colorScheme.secondary,
        side: BorderSide(color: theme.colorScheme.secondary),
      ),
      AppButtonVariant.tertiary => TextButton.styleFrom(
        foregroundColor: theme.colorScheme.secondary,
      ),
      AppButtonVariant.destructive => FilledButton.styleFrom(
        backgroundColor: theme.colorScheme.error,
        foregroundColor: theme.colorScheme.onError,
      ),
    };

    final child = _ButtonContents(
      label: label,
      icon: icon,
      isLoading: isLoading,
    );
    final callback = isLoading ? null : onPressed;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
    );
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(56, 56)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: AppSpacing.x3,
          vertical: AppSpacing.x2,
        ),
      ),
      shape: WidgetStatePropertyAll(shape),
    ).merge(buttonStyle);

    final Widget button = switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.destructive => FilledButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      AppButtonVariant.tertiary => TextButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
    };

    return Semantics(
      button: true,
      enabled: callback != null,
      label: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: expanded
            ? SizedBox(width: double.infinity, child: button)
            : button,
      ),
    );
  }
}

class _ButtonContents extends StatelessWidget {
  const _ButtonContents({
    required this.label,
    required this.icon,
    required this.isLoading,
  });

  final String label;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color;
    final leading = isLoading
        ? SizedBox(
            width: AppSpacing.x2,
            height: AppSpacing.x2,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          )
        : icon == null
        ? null
        : Icon(icon, size: AppSpacing.x2);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading case final widget?) ...[
          widget,
          const SizedBox(width: AppSpacing.x1),
        ],
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
