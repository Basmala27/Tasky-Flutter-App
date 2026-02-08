import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  bool get isPlatformSupported {
    if (kIsWeb) return false;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      return false;
    }
    return true;
  }

  Future<bool> isLocationServiceEnabled() async {
    if (!isPlatformSupported) return false;
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<bool> checkAndRequestPermission() async {
    if (!isPlatformSupported) {
      debugPrint('Location service not supported on this platform');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('Location permissions are denied');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permissions are permanently denied');
      return false;
    }

    return true;
  }

  Future<Position?> getCurrentLocation() async {
    if (!isPlatformSupported) {
      debugPrint('Location service not supported on this platform');
      return null;
    }

    try {
      final hasPermission = await checkAndRequestPermission();
      if (!hasPermission) return null;

      final isEnabled = await isLocationServiceEnabled();
      if (!isEnabled) {
        debugPrint('Location services are disabled');
        return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );

      return position;
    } catch (e) {
      debugPrint('Error getting location: $e');
      try {
        final lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          debugPrint('Using last known position');
          return lastPosition;
        }
      } catch (e) {
        debugPrint('Error getting last known position: $e');
      }
      return null;
    }
  }

  Future<String> getLocationString() async {
    final position = await getCurrentLocation();
    if (position == null) {
      return 'Location unavailable';
    }
    return 'Lat: ${position.latitude.toStringAsFixed(4)}, Lon: ${position.longitude.toStringAsFixed(4)}';
  }

  double calculateDistance(
    double startLat,
    double startLon,
    double endLat,
    double endLon,
  ) {
    return Geolocator.distanceBetween(startLat, startLon, endLat, endLon);
  }
}
