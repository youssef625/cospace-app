import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class MapsService {
  MapsService._();
  static final MapsService instance = MapsService._();

  static Uri googleMapsUri(double lat, double lng) {
    return Uri.https(
      'www.google.com',
      '/maps/search/',
      {'api': '1', 'query': '$lat,$lng'},
    );
  }

  static Uri googleMapsDirectionsUri(double lat, double lng) {
    return Uri.https(
      'www.google.com',
      '/maps/dir/',
      {'api': '1', 'destination': '$lat,$lng'},
    );
  }

  Future<bool> openInGoogleMaps(double lat, double lng) =>
      _launch(googleMapsUri(lat, lng));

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
