import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design_system/eureka_design_system.dart';
import '../core/firebase/firebase_providers.dart';

class SessionLoadingScreen extends StatelessWidget {
  const SessionLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Semantics(
          label: 'Loading your account',
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}

class SessionErrorScreen extends ConsumerWidget {
  const SessionErrorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x3),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.authFormMaxWidth,
            ),
            child: AppEmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'We couldn’t load your account',
              message: 'Check your connection and Firebase emulator status, then try again.',
              action: AppButton(
                label: 'Try again',
                onPressed: () => ref.invalidate(appSessionProvider),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
