import 'package:eureka/features/cardio/presentation/cardio_screen.dart';
import 'package:eureka/core/platform/location_service.dart';
import 'package:eureka/core/platform/health_service.dart';
import 'package:eureka/features/nutrition/presentation/nutrition_screen.dart';
import 'package:eureka/features/recovery/presentation/recovery_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _NoTimerLocationService implements LocationService {
  @override
  Future<bool> ensurePermission() async => true;

  @override
  Stream<LocationPosition> track() => const Stream.empty();
}

void main() {
  testWidgets('nutrition screen shows calories and food-log empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: NutritionScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Today’s nutrition'), findsOneWidget);
    expect(find.text('No food logged'), findsOneWidget);
  });

  testWidgets('cardio screen starts and pauses a web preview run', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationServiceProvider.overrideWithValue(_NoTimerLocationService()),
        ],
        child: const MaterialApp(home: CardioScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start run'));
    await tester.pumpAndSettle();
    expect(find.text('Run in progress'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    expect(find.text('Run paused'), findsOneWidget);
  });

  testWidgets('recovery screen asks for explicit consent', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          healthServiceProvider.overrideWithValue(WebHealthService()),
        ],
        child: const MaterialApp(home: RecoveryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Allow health data'), findsOneWidget);
    await tester.tap(find.text('Allow health data'));
    await tester.pumpAndSettle();

    expect(find.text('Sleep'), findsOneWidget);
    expect(find.text('Resting HR'), findsOneWidget);
  });
}
