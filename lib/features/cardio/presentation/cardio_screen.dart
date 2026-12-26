import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/eureka_design_system.dart';
import '../../../core/app_mode.dart';
import '../../../core/platform/location_service.dart';

final locationServiceProvider = Provider<LocationService>(
  (ref) =>
      isLocalDemo || kIsWeb ? WebLocationService() : PhoneLocationService(),
);

class CardioScreen extends ConsumerStatefulWidget {
  const CardioScreen({super.key});

  @override
  ConsumerState<CardioScreen> createState() => _CardioScreenState();
}

class _CardioScreenState extends ConsumerState<CardioScreen> {
  StreamSubscription<LocationPosition>? _subscription;
  bool _active = false;
  bool _paused = false;
  double _distanceKm = 0;
  LocationPosition? _lastPosition;
  Timer? _elapsedTimer;
  Duration _elapsed = Duration.zero;

  @override
  void dispose() {
    _subscription?.cancel();
    _elapsedTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cardio'),
        leading: IconButton(
          tooltip: 'Back to Today',
          onPressed: () => context.go('/today'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.x2),
        children: [
          Text(
            _active
                ? (_paused ? 'Run paused' : 'Run in progress')
                : 'Ready to move',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.x2),
          AppCard(
            padding: EdgeInsets.zero,
            child: SizedBox(
              height: 220,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.map_outlined,
                        size: AppSpacing.x6,
                        color: theme.colorScheme.secondary,
                      ),
                      const SizedBox(height: AppSpacing.x1),
                      Text(
                        kIsWeb
                            ? 'Web preview · simulated route'
                            : 'Live GPS route',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Row(
            children: [
              Expanded(
                child: AppStatTile(
                  label: 'Distance',
                  value: '${_distanceKm.toStringAsFixed(2)} km',
                ),
              ),
              Expanded(
                child: AppStatTile(
                  label: 'Elapsed',
                  value: _formatElapsed(_elapsed),
                ),
              ),
              Expanded(
                child: const AppStatTile(
                  label: 'Pace',
                  value: '5:24',
                  detail: '/km',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x3),
          if (!_active)
            AppButton(
              label: 'Start run',
              icon: Icons.play_arrow,
              expanded: true,
              onPressed: _start,
            )
          else
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: _paused ? 'Resume' : 'Pause',
                    icon: _paused ? Icons.play_arrow : Icons.pause,
                    expanded: true,
                    onPressed: _togglePause,
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: AppButton(
                    label: 'Finish',
                    variant: AppButtonVariant.secondary,
                    expanded: true,
                    onPressed: _finish,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _start() async {
    final granted = await ref.read(locationServiceProvider).ensurePermission();
    if (!granted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location permission is required to start cardio.'),
        ),
      );
      return;
    }
    setState(() {
      _active = true;
      _paused = false;
    });
    _elapsedTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => _elapsed += const Duration(seconds: 1)),
    );
    _subscription = ref.read(locationServiceProvider).track().listen((
      position,
    ) {
      if (_paused) return;
      final previous = _lastPosition;
      if (previous != null) {
        final meters = GeolocatorDistance.distanceBetween(
          previous.latitude,
          previous.longitude,
          position.latitude,
          position.longitude,
        );
        setState(() => _distanceKm += meters / 1000);
      } else {
        setState(() {});
      }
      _lastPosition = position;
    });
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
  }

  Future<void> _finish() async {
    await _subscription?.cancel();
    _elapsedTimer?.cancel();
    setState(() {
      _active = false;
      _paused = false;
    });
  }

  String _formatElapsed(Duration elapsed) {
    final minutes = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${elapsed.inHours > 0 ? '${elapsed.inHours}:' : ''}$minutes:$seconds';
  }
}

abstract final class GeolocatorDistance {
  static double distanceBetween(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    const earthRadius = 6371000.0;
    double radians(double degrees) => degrees * 3.141592653589793 / 180;
    final lat1 = radians(startLatitude);
    final lat2 = radians(endLatitude);
    final deltaLat = radians(endLatitude - startLatitude);
    final deltaLng = radians(endLongitude - startLongitude);
    final sinLat = math.sin(deltaLat / 2);
    final sinLng = math.sin(deltaLng / 2);
    final haversine =
        sinLat * sinLat + math.cos(lat1) * math.cos(lat2) * sinLng * sinLng;
    final c = 2 * math.asin(math.sqrt(haversine.clamp(0.0, 1.0)));
    return earthRadius * c;
  }
}
