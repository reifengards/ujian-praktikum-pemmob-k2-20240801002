import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  final bool isFallback;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    required this.isFallback,
  });
}

class LocationService {
  // Fallback coordinates: Universitas Esa Unggul
  static const double fallbackLatitude = -6.1856;
  static const double fallbackLongitude = 106.7797;

  Future<LocationResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          latitude: fallbackLatitude,
          longitude: fallbackLongitude,
          isFallback: true,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResult(
            latitude: fallbackLatitude,
            longitude: fallbackLongitude,
            isFallback: true,
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          latitude: fallbackLatitude,
          longitude: fallbackLongitude,
          isFallback: true,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 4),
        ),
      );

      return LocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        isFallback: false,
      );
    } catch (_) {
      return const LocationResult(
        latitude: fallbackLatitude,
        longitude: fallbackLongitude,
        isFallback: true,
      );
    }
  }
}
