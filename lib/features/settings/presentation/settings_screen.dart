import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../../../core/app_mode.dart';
import '../../../core/firebase/firebase_providers.dart';

final unitsProvider = NotifierProvider<UnitsController, bool>(
  UnitsController.new,
);

class UnitsController extends Notifier<bool> {
  static const _key = 'eureka.settings.metric';

  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    state = preferences.getBool(_key) ?? true;
  }

  Future<void> setMetric(bool value) async {
    state = value;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_key, value);
  }
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _analytics = false;
  bool _notifications = false;
  bool _healthData = false;
  bool _deleting = false;
  String? _message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metric = ref.watch(unitsProvider);
    final session = ref.watch(appSessionProvider).value;
    final email = session?.user?.email ?? 'Signed-in account';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.go('/today'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x2),
        children: [
          Text('Settings', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.x2),
          AppCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Metric units'),
                  subtitle: const Text('Kilograms, kilometres, and litres'),
                  value: metric,
                  onChanged: (value) =>
                      ref.read(unitsProvider.notifier).setMetric(value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notifications'),
                  subtitle: const Text('Smart workout reminders'),
                  value: _notifications,
                  onChanged: (value) => setState(() => _notifications = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Anonymous analytics'),
                  subtitle: const Text('Optional product improvement data'),
                  value: _analytics,
                  onChanged: (value) => setState(() => _analytics = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Text('Privacy', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.x1),
          AppCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Health data access'),
                  subtitle: const Text(
                    'Sleep and resting heart-rate reads remain opt-in.',
                  ),
                  value: _healthData,
                  onChanged: (value) => setState(() => _healthData = value),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Export my data'),
                  subtitle: const Text('View a local JSON export'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _exportData,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Text('Account', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.x1),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(email, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.x2),
                AppButton(
                  label: 'Sign out',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => ref.read(authRepositoryProvider).signOut(),
                ),
                const SizedBox(height: AppSpacing.x2),
                AppButton(
                  label: 'Delete account',
                  variant: AppButtonVariant.destructive,
                  isLoading: _deleting,
                  onPressed: _deleting ? null : _confirmDelete,
                ),
                if (_message != null) ...[
                  const SizedBox(height: AppSpacing.x2),
                  Text(_message!, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData() async {
    final preferences = await SharedPreferences.getInstance();
    final export = <String, dynamic>{
      'exportedAtEpochMillis': DateTime.now().millisecondsSinceEpoch,
      'unitPreference': preferences.getBool('eureka.settings.metric') ?? true,
      'nutritionEntries':
          preferences.getStringList('eureka.nutrition.entries') ?? <String>[],
      'completedWorkouts': preferences
          .getKeys()
          .where((key) => key.startsWith('eureka.completedWorkouts.'))
          .toList(),
    };
    final uid = ref.read(appSessionProvider).value?.user?.id;
    if (uid != null) {
      export['profile'] = ref.read(appSessionProvider).value?.profile?.toJson();
    }
    if (!mounted) return;
    await showAppBottomSheet<void>(
      context: context,
      title: 'Your data export',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            const JsonEncoder.withIndent('  ').convert(export),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showAppBottomSheet<bool>(
      context: context,
      title: 'Delete Eureka account?',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This permanently removes your account and Eureka data. '
            'This action cannot be undone.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.x3),
          AppButton(
            label: 'Cancel',
            variant: AppButtonVariant.secondary,
            expanded: true,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          const SizedBox(height: AppSpacing.x1),
          AppButton(
            label: 'Delete permanently',
            variant: AppButtonVariant.destructive,
            expanded: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _deleteAccount();
  }

  Future<void> _deleteAccount() async {
    setState(() => _deleting = true);
    try {
      if (isLocalDemo) {
        await ref.read(authRepositoryProvider).deleteAccount();
      } else {
        final functions = FirebaseFunctions.instanceFor(region: 'us-central1');
        if (kDebugMode) {
          functions.useFunctionsEmulator('127.0.0.1', 5001);
        }
        await functions.httpsCallable('deleteMyAccount').call();
        await ref.read(authRepositoryProvider).signOut();
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _message = 'Account deletion is unavailable. Try again later or contact support.',
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }
}
