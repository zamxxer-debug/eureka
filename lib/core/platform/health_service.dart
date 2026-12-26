import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

class RecoverySample {
  const RecoverySample({
    required this.sleepHours,
    required this.restingHeartRate,
  });

  final double sleepHours;
  final int restingHeartRate;
}

abstract interface class HealthService {
  Future<bool> requestConsent();
  Future<RecoverySample?> latest();
}

class WebHealthService implements HealthService {
  @override
  Future<bool> requestConsent() async => true;

  @override
  Future<RecoverySample?> latest() async {
    return const RecoverySample(sleepHours: 7.6, restingHeartRate: 58);
  }
}

class PhoneHealthService implements HealthService {
  final _health = Health();

  @override
  Future<bool> requestConsent() async {
    if (kIsWeb) return true;
    return _health.requestAuthorization(
      const [HealthDataType.SLEEP_ASLEEP, HealthDataType.RESTING_HEART_RATE],
      permissions: const [HealthDataAccess.READ, HealthDataAccess.READ],
    );
  }

  @override
  Future<RecoverySample?> latest() async {
    if (kIsWeb) return null;
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 7));
    final points = await _health.getHealthDataFromTypes(
      types: const [
        HealthDataType.SLEEP_ASLEEP,
        HealthDataType.RESTING_HEART_RATE,
      ],
      startTime: start,
      endTime: now,
      limit: 100,
    );
    if (points.isEmpty) return null;

    double sleepHours = 0;
    int restingHeartRate = 0;
    for (final point in points) {
      if (point.type == HealthDataType.SLEEP_ASLEEP) {
        if (point.value is NumericHealthValue) {
          sleepHours = (point.value as NumericHealthValue).numericValue
              .toDouble();
        }
      }
      if (point.type == HealthDataType.RESTING_HEART_RATE) {
        if (point.value is NumericHealthValue) {
          restingHeartRate = (point.value as NumericHealthValue).numericValue
              .round();
        }
      }
    }
    return RecoverySample(
      sleepHours: sleepHours,
      restingHeartRate: restingHeartRate,
    );
  }
}
