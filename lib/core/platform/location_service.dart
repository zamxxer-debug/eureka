import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationPosition {
  const LocationPosition({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

abstract interface class LocationService {
  Future<bool> ensurePermission();
  Stream<LocationPosition> track();
}

class WebLocationService implements LocationService {
  @override
  Future<bool> ensurePermission() async => true;

  @override
  Stream<LocationPosition> track() async* {
    for (var index = 0; index < 20; index++) {
      await Future<void>.delayed(const Duration(seconds: 1));
      yield LocationPosition(
        latitude: 37.7749 + index * 0.0002,
        longitude: -122.4194 + index * 0.0003,
      );
    }
  }
}

class PhoneLocationService implements LocationService {
  @override
  Future<bool> ensurePermission() async {
    if (kIsWeb) return true;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {
      return false;
    }
    return Geolocator.isLocationServiceEnabled();
  }

  @override
  Stream<LocationPosition> track() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      ),
    ).map(
      (position) => LocationPosition(
        latitude: position.latitude,
        longitude: position.longitude,
      ),
    );
  }
}
