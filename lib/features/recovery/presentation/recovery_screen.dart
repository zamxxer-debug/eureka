import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../../../core/app_mode.dart';
import '../../../core/platform/health_service.dart';

final healthServiceProvider = Provider<HealthService>(
  (ref) => isLocalDemo || kIsWeb ? WebHealthService() : PhoneHealthService(),
);

final recoveryProvider = FutureProvider.autoDispose<RecoverySample?>((ref) {
  return ref.watch(healthServiceProvider).latest();
});

class RecoveryScreen extends ConsumerStatefulWidget {
  const RecoveryScreen({super.key});

  @override
  ConsumerState<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends ConsumerState<RecoveryScreen> {
  bool _consented = false;
  bool _requesting = false;
  String? _message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recovery = ref.watch(recoveryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recovery'),
        leading: IconButton(
          tooltip: 'Back to Today',
          onPressed: () => context.go('/today'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x2),
        children: [
          Text('Recovery snapshot', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.x2),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kIsWeb
                      ? 'Web preview · sample health data'
                      : 'Health Connect / HealthKit',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  'Sleep and resting heart rate are used only to show a general recovery picture.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.x2),
                if (!_consented)
                  AppButton(
                    label: 'Allow health data',
                    icon: Icons.favorite_outline,
                    expanded: true,
                    isLoading: _requesting,
                    onPressed: _requesting ? null : _requestConsent,
                  )
                else
                  recovery.when(
                    data: (sample) {
                      if (sample == null) {
                        return const AppEmptyState(
                          icon: Icons.favorite_border,
                          title: 'No recovery data',
                          message: 'No readable sleep or resting-heart-rate samples were found.',
                        );
                      }
                      return Row(
                        children: [
                          Expanded(
                            child: AppStatTile(
                              label: 'Sleep',
                              value:
                                  '${sample.sleepHours.toStringAsFixed(1)} h',
                              icon: Icons.nights_stay_outlined,
                            ),
                          ),
                          Expanded(
                            child: AppStatTile(
                              label: 'Resting HR',
                              value: '${sample.restingHeartRate}',
                              detail: 'bpm',
                              icon: Icons.monitor_heart_outlined,
                            ),
                          ),
                        ],
                      );
                    },
                    error: (_, _) =>
                        const Text('Health data is temporarily unavailable.'),
                    loading: () => const CircularProgressIndicator(),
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

  Future<void> _requestConsent() async {
    setState(() => _requesting = true);
    final consent = await ref.read(healthServiceProvider).requestConsent();
    if (!mounted) return;
    setState(() {
      _requesting = false;
      _consented = consent;
      _message = consent
          ? 'Consent granted. Eureka can read only the requested health types.'
          : 'Health access was not granted.';
    });
    if (consent) ref.invalidate(recoveryProvider);
  }
}
