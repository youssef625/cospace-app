import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

/// Representation of GPS coordinates.
class GpsCoordinates extends Equatable {
  final double latitude;
  final double longitude;

  const GpsCoordinates({
    required this.latitude,
    required this.longitude,
  });

  String get formatted =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  @override
  List<Object?> get props => [latitude, longitude];
}

/// Custom exceptions for location service.
class LocationServiceDisabledException implements Exception {
  const LocationServiceDisabledException();
  @override
  String toString() => 'Location services are disabled on this device.';
}

class LocationPermissionDeniedException implements Exception {
  const LocationPermissionDeniedException();
  @override
  String toString() => 'Location permission was denied by user.';
}

class LocationPermissionPermanentlyDeniedException implements Exception {
  const LocationPermissionPermanentlyDeniedException();
  @override
  String toString() =>
      'Location permissions are permanently denied. Please enable them from system settings.';
}

/// Service wrapping [Geolocator] to enforce automatic GPS capture
/// and prevent manual coordinate entry.
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  /// Requests permissions and fetches the current device coordinates.
  Future<GpsCoordinates> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceDisabledException();
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationPermissionDeniedException();
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionPermanentlyDeniedException();
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: kIsWeb ? LocationAccuracy.medium : LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      ),
    );

    return GpsCoordinates(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  /// Opens the device app settings page (no-op on Web).
  Future<bool> openAppSettings() {
    if (kIsWeb) return Future.value(false);
    return Geolocator.openAppSettings();
  }

  /// Opens the location settings page (no-op on Web).
  Future<bool> openLocationSettings() {
    if (kIsWeb) return Future.value(false);
    return Geolocator.openLocationSettings();
  }

  /// Builds the universal Google Maps URL for [lat], [lng].
  static Uri googleMapsUri(double lat, double lng) {
    return Uri.https(
      'www.google.com',
      '/maps/search/',
      {'api': '1', 'query': '$lat,$lng'},
    );
  }

  /// Opens [lat], [lng] in Google Maps (new tab on Web, Maps app or browser on Android).
  Future<bool> openInGoogleMaps(double lat, double lng) async {
    final uri = googleMapsUri(lat, lng);
    try {
      return await launchUrl(
        uri,
        mode: kIsWeb
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
    } catch (_) {
      return false;
    }
  }
}
