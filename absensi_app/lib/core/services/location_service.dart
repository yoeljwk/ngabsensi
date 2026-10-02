import 'package:geolocator/geolocator.dart';

/// Hasil dari pengambilan lokasi GPS.
class LocationResult {
  final bool isSuccess;
  final double? latitude;
  final double? longitude;
  final double? accuracy; // dalam meter
  final String message;

  const LocationResult({
    required this.isSuccess,
    this.latitude,
    this.longitude,
    this.accuracy,
    required this.message,
  });

  String get coordinatesText {
    if (latitude != null && longitude != null) {
      return '${latitude!.toStringAsFixed(6)}, ${longitude!.toStringAsFixed(6)}';
    }
    return '-';
  }

  /// Label akurasi GPS untuk ditampilkan ke pengguna.
  String get accuracyLabel {
    if (accuracy == null) return '-';
    if (accuracy! <= 10) return 'Sangat Tinggi';
    if (accuracy! <= 30) return 'Tinggi';
    if (accuracy! <= 100) return 'Sedang';
    return 'Rendah';
  }

  /// Jarak simulasi dari titik kantor (12 m default / placeholder).
  static const double officeDistanceMeters = 12;
  static const double officeRadiusMeters = 100;

  bool get isWithinOffice => officeDistanceMeters <= officeRadiusMeters;
}

class LocationService {
  static Future<LocationResult> getCurrentLocation() async {
    try {
      // 1. Cek apakah layanan GPS aktif
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          isSuccess: false,
          message: 'Layanan lokasi (GPS) di HP sedang nonaktif. Silakan aktifkan GPS.',
        );
      }

      // 2. Cek izin lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResult(
            isSuccess: false,
            message: 'Izin akses lokasi ditolak oleh pengguna.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          isSuccess: false,
          message: 'Izin lokasi ditolak permanen. Buka Pengaturan HP untuk mengizinkan.',
        );
      }

      // 3. Ambil posisi GPS saat ini
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return LocationResult(
        isSuccess: true,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        message: 'Lokasi terdeteksi',
      );
    } catch (e) {
      return LocationResult(
        isSuccess: false,
        message: 'Gagal mendapatkan lokasi: ${e.toString()}',
      );
    }
  }
}
