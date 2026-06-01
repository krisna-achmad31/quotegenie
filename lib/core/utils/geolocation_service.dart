import 'package:geolocator/geolocator.dart';

import '../error/exceptions.dart';

/// Service untuk detect lokasi user.
/// Dipakai untuk auto-lock country code di login flow.
///
/// PENTING: Karena BE belum ada, kita pakai default fallback ke India (+91)
/// supaya flow tetap jalan kalau permission denied / di simulator.
abstract class GeolocationService {
  Future<DetectedCountry> detectCountry();
}

class DetectedCountry {
  final String countryCode;       // ISO 3166-1 alpha-2, e.g. "IN", "AU"
  final String dialCode;          // e.g. "+91", "+61"
  final String countryName;
  final double? latitude;
  final double? longitude;

  const DetectedCountry({
    required this.countryCode,
    required this.dialCode,
    required this.countryName,
    this.latitude,
    this.longitude,
  });

  /// Default fallback (India). Dipakai kalau permission denied atau geolocation gagal.
  /// Klien menarget market India dulu — jadi ini safe default.
  static const DetectedCountry fallback = DetectedCountry(
    countryCode: 'IN',
    dialCode: '+91',
    countryName: 'India',
  );
}

class GeolocationServiceImpl implements GeolocationService {
  /// Mapping kasar lat/long → country. Phase 1 cukup region check sederhana.
  /// Production: pakai reverse geocoding service.
  ///
  /// Karena ini dummy, kita pakai logic simple:
  /// - kalau gagal / denied → fallback India
  /// - kalau berhasil → cek longitude range untuk India vs Australia
  @override
  Future<DetectedCountry> detectCountry() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final requested = await Geolocator.requestPermission();
        if (requested == LocationPermission.denied ||
            requested == LocationPermission.deniedForever) {
          return DetectedCountry.fallback;
        }
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return DetectedCountry.fallback;

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return _mapPositionToCountry(position.latitude, position.longitude);
    } catch (_) {
      // Fail silently → fallback. Country lock harus tetap jalan.
      return DetectedCountry.fallback;
    }
  }

  /// Rough geo-bounding box. Phase 2 → ganti reverse geocoding API.
  DetectedCountry _mapPositionToCountry(double lat, double lng) {
    // India bounding box approx
    if (lat >= 8.0 && lat <= 37.0 && lng >= 68.0 && lng <= 97.0) {
      return DetectedCountry(
        countryCode: 'IN',
        dialCode: '+91',
        countryName: 'India',
        latitude: lat,
        longitude: lng,
      );
    }
    // Australia bounding box approx
    if (lat >= -44.0 && lat <= -10.0 && lng >= 112.0 && lng <= 154.0) {
      return DetectedCountry(
        countryCode: 'AU',
        dialCode: '+61',
        countryName: 'Australia',
        latitude: lat,
        longitude: lng,
      );
    }
    // Indonesia (untuk testing lokal Krisna 🇮🇩)
    if (lat >= -11.0 && lat <= 6.0 && lng >= 95.0 && lng <= 141.0) {
      return DetectedCountry(
        countryCode: 'ID',
        dialCode: '+62',
        countryName: 'Indonesia',
        latitude: lat,
        longitude: lng,
      );
    }
    return DetectedCountry.fallback;
  }
}
