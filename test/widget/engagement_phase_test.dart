import 'package:eureka/features/coach/presentation/coach_screen.dart';
import 'package:eureka/features/engagement/presentation/engagement_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('engagement controls default to opt-out', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: EngagementScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Stay encouraged'), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile).first).value,
      false,
    );
  });

  testWidgets('coach requires a sufficiently detailed prompt', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: CoachScreen())),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'help');
    await tester.tap(find.text('Ask coach'));
    await tester.pumpAndSettle();

    expect(
      find.text('Add a little more detail before asking.'),
      findsOneWidget,
    );
  });
}
