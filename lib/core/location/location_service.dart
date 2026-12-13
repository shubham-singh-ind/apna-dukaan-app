import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Why the current location couldn't be read, with a message for the user and
/// whether opening settings could fix it.
class LocationFailure implements Exception {
  const LocationFailure(this.message, {this.fix = LocationFix.none});
  final String message;
  final LocationFix fix;

  @override
  String toString() => message;
}

enum LocationFix { none, openLocationSettings, openAppSettings }

/// Reads the device's current position (asks for permission when needed).
/// Swapped for a fake in tests.
class LocationService {
  const LocationService();

  Future<LatLng> current() async {
    if (!kIsWeb && !await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(
        'Location is turned off. Turn it on to find your shop.',
        fix: LocationFix.openLocationSettings,
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw const LocationFailure('Location permission was not given. You can still move the map by hand.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationFailure(
        kIsWeb
            ? 'Location is blocked for this site. Allow it in the browser’s site settings.'
            : 'Location permission is blocked. Allow it in the app settings.',
        fix: kIsWeb ? LocationFix.none : LocationFix.openAppSettings,
      );
    }
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)),
      );
      return LatLng(p.latitude, p.longitude);
    } catch (_) {
      throw const LocationFailure("Couldn't get your location. Try again outdoors, or move the map by hand.");
    }
  }

  Future<void> openSettings(LocationFix fix) async {
    switch (fix) {
      case LocationFix.openLocationSettings:
        await Geolocator.openLocationSettings();
      case LocationFix.openAppSettings:
        await Geolocator.openAppSettings();
      case LocationFix.none:
        break;
    }
  }
}

final locationServiceProvider = Provider<LocationService>((_) => const LocationService());
