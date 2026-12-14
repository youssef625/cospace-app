import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Launches external map views and turn-by-turn directions across Web and Android.
class MapsService {
  MapsService._();
  static final MapsService instance = MapsService._();

  /// Universal Google Maps pin URI for [lat], [lng].
  static Uri googleMapsUri(double lat, double lng) {
    return Uri.https(
      'www.google.com',
      '/maps/search/',
      {'api': '1', 'query': '$lat,$lng'},
    );
  }

  /// Universal Google Maps directions URI to [lat], [lng].
  static Uri googleMapsDirectionsUri(double lat, double lng) {
    return Uri.https(
      'www.google.com',
      '/maps/dir/',
      {'api': '1', 'destination': '$lat,$lng'},
    );
  }

  /// Opens [lat], [lng] in Google Maps.
  Future<bool> openInGoogleMaps(double lat, double lng) =>
      _launch(googleMapsUri(lat, lng));

  /// Opens turn-by-turn directions to [lat], [lng] in Google Maps.
  Future<bool> openDirections(double lat, double lng) =>
      _launch(googleMapsDirectionsUri(lat, lng));

  Future<bool> _launch(Uri uri) async {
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
