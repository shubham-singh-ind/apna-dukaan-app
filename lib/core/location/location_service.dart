import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Why the current location couldn't be read (shown with `context.l10n.locationError`) and
/// whether opening settings could fix it.
class LocationFailure implements Exception {
  const LocationFailure(this.problem, {this.fix = LocationFix.none});
  final LocationProblem problem;
  final LocationFix fix;

  @override
  String toString() => 'LocationFailure(${problem.name})';
}

enum LocationProblem { turnedOff, denied, blockedInBrowser, blocked, failed }

enum LocationFix { none, openLocationSettings, openAppSettings }

/// Reads the device's current position (asks for permission when needed).
/// Swapped for a fake in tests.
class LocationService {
  const LocationService();

  Future<LatLng> current() async {
    if (!kIsWeb && !await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(LocationProblem.turnedOff, fix: LocationFix.openLocationSettings);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(LocationProblem.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        kIsWeb ? LocationProblem.blockedInBrowser : LocationProblem.blocked,
        fix: kIsWeb ? LocationFix.none : LocationFix.openAppSettings,
      );
    }
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)),
      );
      return LatLng(p.latitude, p.longitude);
    } catch (_) {
      throw const LocationFailure(LocationProblem.failed);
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
