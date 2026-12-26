import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/eureka_design_system.dart';

class EngagementScreen extends ConsumerStatefulWidget {
  const EngagementScreen({super.key});

  @override
  ConsumerState<EngagementScreen> createState() => _EngagementScreenState();
}

class _EngagementScreenState extends ConsumerState<EngagementScreen> {
  bool _reminders = false;
  bool _challenges = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.go('/today'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x2),
        children: [
          Text('Stay encouraged', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.x2),
          AppCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Smart reminders'),
                  subtitle: const Text(
                    'Get a helpful reminder only when an upcoming session fits your schedule.',
                  ),
                  value: _reminders,
                  onChanged: (value) => setState(() => _reminders = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Friends and challenges'),
                  subtitle: const Text(
                    'Participation is opt-in and profile/activity visibility stays private by default.',
                  ),
                  value: _challenges,
                  onChanged: (value) => setState(() => _challenges = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Text('Badges', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.x1),
          Wrap(
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            children: [
              _badge(context, Icons.looks_one, 'First session'),
              _badge(context, Icons.local_fire_department, '5-day streak'),
              _badge(context, Icons.repeat, 'Consistency'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context, IconData icon, String label) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 104,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.x2),
        child: Column(
          children: [
            Icon(icon, size: AppSpacing.x4, color: theme.colorScheme.secondary),
            const SizedBox(height: AppSpacing.x1),
            Text(
              label,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
