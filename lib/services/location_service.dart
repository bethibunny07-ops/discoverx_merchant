
import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Gets the device's current location.
  static Future<Position> getLiveLocation() async {
    final serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception(
        'Location services are disabled. Please enable GPS.',
      );
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception(
        'Location permission was denied. Please allow location access.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission is permanently denied. '
        'Enable it in your phone settings.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );

    validateCoordinates(
      position.latitude,
      position.longitude,
    );

    return position;
  }

  /// Checks whether coordinates are valid geographic values.
  static void validateCoordinates(double lat, double lng) {
    if (!lat.isFinite ||
        !lng.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      throw Exception('Invalid GPS coordinates received.');
    }

    // Zero-zero is geographically valid, so it cannot be
    // rejected universally. The app must verify it matches
    // the actual shop location before saving.
  }

  /// Returns distance between two coordinates in meters.
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    validateCoordinates(lat1, lon1);
    validateCoordinates(lat2, lon2);

    return Geolocator.distanceBetween(
      lat1,
      lon1,
      lat2,
      lon2,
    );
  }

  /// Checks whether a distance is within 50 meters.
  static bool isWithin50m(double distance) {
    return distance.isFinite && distance >= 0 && distance <= 50;
  }
}
