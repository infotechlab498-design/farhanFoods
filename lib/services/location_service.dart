import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../core/utils/app_exceptions.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  final String street;
  final String area;
  final String city;
  final String formattedAddress;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    this.street = '',
    this.area = '',
    this.city = '',
    required this.formattedAddress,
  });
}

class LocationService {
  /// Requests foreground location permission ONLY when explicitly triggered
  /// by the customer during checkout. Never requests background location.
  Future<LocationResult> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const AppException(
        'Location services are turned off on your device. You can enable GPS or enter your address manually.',
        code: 'location-disabled',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const AppException(
          'Location permission was denied. Please enter your delivery address manually.',
          code: 'permission-denied',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const AppException(
        'Location permission is permanently denied in device settings. Please enter your delivery address manually or enable it in Settings.',
        code: 'permission-denied-forever',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    var street = '';
    var area = '';
    var city = '';
    var formatted =
        '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';

    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        street = [place.subThoroughfare, place.thoroughfare]
            .where((s) => s != null && s.trim().isNotEmpty)
            .join(' ');
        area = (place.subLocality ?? '').trim();
        city = (place.locality ?? place.administrativeArea ?? '').trim();

        final parts = [
          street,
          area,
          city,
        ].where((p) => p.isNotEmpty).toList();
        if (parts.isNotEmpty) {
          formatted = parts.join(', ');
        }
      }
    } catch (_) {
      // Reverse geocoding can fail offline; coordinates are still valid.
    }

    return LocationResult(
      latitude: position.latitude,
      longitude: position.longitude,
      street: street,
      area: area,
      city: city,
      formattedAddress: formatted,
    );
  }
}
