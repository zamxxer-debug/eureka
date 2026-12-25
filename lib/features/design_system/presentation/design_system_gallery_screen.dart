import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/eureka_app.dart';
import '../../../core/design_system/eureka_design_system.dart';

class DesignSystemGalleryScreen extends ConsumerStatefulWidget {
  const DesignSystemGalleryScreen({super.key});

  @override
  ConsumerState<DesignSystemGalleryScreen> createState() =>
      _DesignSystemGalleryScreenState();
}

class _DesignSystemGalleryScreenState
    extends ConsumerState<DesignSystemGalleryScreen> {
  final _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eureka'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: ref.read(themeModeProvider.notifier).toggle,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          const SizedBox(width: AppSpacing.x1),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) => Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: constraints.maxWidth > AppBreakpoints.galleryMaxWidth
                  ? AppBreakpoints.galleryMaxWidth
                  : constraints.maxWidth,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x2,
                  AppSpacing.x2,
                  AppSpacing.x2,
                  AppSpacing.x6,
                ),
                children: [
                  Text(
                    'Built for your next breakthrough.',
                    style: theme.textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.x1),
                  Text(
                    'A living preview of Eureka’s visual language and shared components.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.72,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  _sectionTitle(context, 'Buttons'),
                  AppCard(
                    child: Wrap(
                      spacing: AppSpacing.x1,
                      runSpacing: AppSpacing.x1,
                      children: [
                        AppButton(
                          label: 'Primary action',
                          icon: Icons.bolt,
                          onPressed: () => _showButtonFeedback('Primary'),
                        ),
                        AppButton(
                          label: 'Secondary',
                          variant: AppButtonVariant.secondary,
                          onPressed: () => _showButtonFeedback('Secondary'),
                        ),
                        AppButton(
                          label: 'Text action',
                          variant: AppButtonVariant.tertiary,
                          onPressed: () => _showButtonFeedback('Text'),
                        ),
                        AppButton(
                          label: 'Delete',
                          variant: AppButtonVariant.destructive,
                          onPressed: () => _showButtonFeedback('Destructive'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  _sectionTitle(context, 'Activity and stats'),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const AppProgressRing(
                              value: 0.72,
                              valueLabel: '72%',
                              caption: 'weekly goal',
                              semanticLabel: 'Weekly activity goal',
                            ),
                            const SizedBox(width: AppSpacing.x3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'You’re finding your rhythm',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.x1),
                                  Text(
                                    'Three sessions this week. One more brings you to your goal.',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.72),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.x3),
                        LayoutBuilder(
                          builder: (context, tileConstraints) {
                            final columns =
                                tileConstraints.maxWidth >=
                                    AppBreakpoints.threeColumnCards
                                ? 3
                                : 2;
                            final tileWidth =
                                (tileConstraints.maxWidth -
                                    AppSpacing.x2 * (columns - 1)) /
                                columns;

                            return Wrap(
                              spacing: AppSpacing.x2,
                              runSpacing: AppSpacing.x3,
                              children: [
                                SizedBox(
                                  width: tileWidth,
                                  child: const AppStatTile(
                                    label: 'Sessions',
                                    value: '3',
                                    detail: 'this week',
                                    icon: Icons.fitness_center,
                                  ),
                                ),
                                SizedBox(
                                  width: tileWidth,
                                  child: const AppStatTile(
                                    label: 'Active time',
                                    value: '2h 18m',
                                    detail: 'this week',
                                    icon: Icons.timer_outlined,
                                  ),
                                ),
                                SizedBox(
                                  width: tileWidth,
                                  child: AppStatTile(
                                    label: 'Streak',
                                    value: '5 days',
                                    detail: 'personal best: 12',
                                    icon: Icons.local_fire_department_outlined,
                                    accentColor:
                                        theme.brightness == Brightness.dark
                                        ? AppColors.warningDark
                                        : AppColors.warningLight,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Training volume',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.x1),
                        Text(
                          'Illustrative weekly trend',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.72,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x2),
                        const AppLineChart(
                          points: [
                            FlSpot(0, 35),
                            FlSpot(1, 48),
                            FlSpot(2, 42),
                            FlSpot(3, 67),
                            FlSpot(4, 61),
                            FlSpot(5, 82),
                          ],
                          semanticLabel: 'Illustrative training volume trend',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  _sectionTitle(context, 'Inputs and sheets'),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppInput(
                          controller: _inputController,
                          label: 'Workout note',
                          hint: 'How did today feel?',
                          prefixIcon: Icons.edit_note,
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: AppSpacing.x2),
                        AppButton(
                          label: 'Open bottom sheet',
                          variant: AppButtonVariant.secondary,
                          icon: Icons.keyboard_arrow_up,
                          onPressed: _openSheet,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  _sectionTitle(context, 'Loading and empty states'),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Skeleton loader',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.x2),
                        const AppSkeletonLoader(width: 176),
                        const SizedBox(height: AppSpacing.x1),
                        const AppSkeletonLoader(width: 240),
                        const SizedBox(height: AppSpacing.x3),
                        const Divider(),
                        const SizedBox(height: AppSpacing.x2),
                        const AppEmptyState(
                          icon: Icons.auto_graph,
                          title: 'Your progress starts here',
                          message: 'Log your first session to see strength and consistency trends.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  _sectionTitle(context, 'Semantic colors'),
                  AppCard(
                    child: Wrap(
                      spacing: AppSpacing.x3,
                      runSpacing: AppSpacing.x2,
                      children: [
                        _semanticColor(
                          context,
                          'Success',
                          theme.brightness == Brightness.dark
                              ? AppColors.successDark
                              : AppColors.successLight,
                        ),
                        _semanticColor(
                          context,
                          'Warning',
                          theme.brightness == Brightness.dark
                              ? AppColors.warningDark
                              : AppColors.warningLight,
                        ),
                        _semanticColor(
                          context,
                          'Error',
                          theme.brightness == Brightness.dark
                              ? AppColors.errorDark
                              : AppColors.errorLight,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x2),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }

  Widget _semanticColor(BuildContext context, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(radius: AppSpacing.x1, backgroundColor: color),
        const SizedBox(width: AppSpacing.x1),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  void _showButtonFeedback(String variant) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$variant button preview activated.')),
    );
  }

  Future<void> _openSheet() {
    return showAppBottomSheet<void>(
      context: context,
      title: 'A focused moment',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bottom sheets keep a quick action close at hand without losing your place.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.x3),
          AppButton(
            label: 'Got it',
            expanded: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
