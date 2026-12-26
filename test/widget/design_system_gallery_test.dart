import 'package:eureka/app/eureka_app.dart';
import 'package:eureka/core/design_system/app_theme.dart';
import 'package:eureka/features/design_system/presentation/design_system_gallery_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:eureka/core/design_system/components/app_progress_ring.dart';

void main() {
  testWidgets('gallery renders shared components and switches themes', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: _GalleryHarness()));

    expect(find.text('Built for your next breakthrough.'), findsOneWidget);
    expect(find.text('Primary action'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Training volume'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Training volume'), findsOneWidget);
    expect(find.byTooltip('Switch to light theme'), findsOneWidget);

    await tester.tap(find.byTooltip('Switch to light theme'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Switch to dark theme'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.light,
    );
  });

  testWidgets('bottom sheet preview opens and dismisses', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: _GalleryHarness()));

    await tester.scrollUntilVisible(
      find.text('Open bottom sheet'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Open bottom sheet'));
    await tester.pumpAndSettle();
    expect(find.text('A focused moment'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('A focused moment'), findsNothing);
  });

  testWidgets('progress ring clamps values and honors reduced motion', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const Scaffold(
            body: AppProgressRing(
              value: 1.4,
              valueLabel: '100%',
              caption: 'goal',
              semanticLabel: 'Weekly activity goal',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      1,
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Weekly activity goal')).value,
      '100%',
    );
    semantics.dispose();
  });
}

class _GalleryHarness extends ConsumerWidget {
  const _GalleryHarness();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      home: const DesignSystemGalleryScreen(),
    );
  }
}
