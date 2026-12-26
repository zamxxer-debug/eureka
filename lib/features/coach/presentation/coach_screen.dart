import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../../../core/app_mode.dart';

class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});

  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  String? _advice;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI coach'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.go('/today'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x2),
        children: [
          Text('Get a safer next step', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.x1),
          Text(
            'AI guidance is optional and can be wrong. It does not replace professional medical or coaching advice.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ask about a plan', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.x2),
                TextField(
                  controller: _controller,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Example: I am starting 3 days per week. Suggest a conservative full-body plan.',
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                AppButton(
                  label: 'Ask coach',
                  icon: Icons.auto_awesome,
                  expanded: true,
                  isLoading: _loading,
                  onPressed: _loading ? null : _ask,
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    _error!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                if (_advice != null) ...[
                  const SizedBox(height: AppSpacing.x2),
                  Text(_advice!, style: theme.textTheme.bodyLarge),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _ask() async {
    final prompt = _controller.text.trim();
    if (prompt.length < 10) {
      setState(() => _error = 'Add a little more detail before asking.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _advice = null;
    });
    try {
      if (isLocalDemo) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        if (!mounted) return;
        setState(() => _advice = _localAdvice(prompt));
        return;
      }
      final functions = FirebaseFunctions.instanceFor(region: 'us-central1');
      if (kDebugMode) {
        functions.useFunctionsEmulator('127.0.0.1', 5001);
      }
      final result = await functions
          .httpsCallable('getCoachAdvice')
          .call<Map<String, dynamic>>({'prompt': prompt});
      final advice = result.data['advice'];
      if (!mounted) return;
      setState(
        () => _advice = advice is String ? advice : 'The coach could not form a safe recommendation. Try again later.',
      );
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = 'The coach is unavailable, rate-limited, or not configured. Try again later.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _localAdvice(String prompt) {
    final normalized = prompt.toLowerCase();
    if (normalized.contains('chest pain') ||
        normalized.contains("can't breathe") ||
        normalized.contains('fainting')) {
      return 'Stop activity and seek urgent professional help for chest pain, trouble breathing, fainting, or other emergency symptoms.';
    }
    if (normalized.contains('calorie') || normalized.contains('weight loss')) {
      return 'Keep any nutrition change modest and sustainable. Avoid aggressive restriction; consult a qualified clinician for personal calorie guidance.';
    }
    return 'Demo suggestion: start with 2–3 moderate sessions per week, leave a few comfortable reps in reserve, and increase training gradually. This is general guidance, not medical advice.';
  }
}
