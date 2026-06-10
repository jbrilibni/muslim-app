import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {

  static Future<Position?> getPosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) return null;

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
    } catch (e) {
      print("LOCATION ERROR: $e");
      return null;
    }
  }

  /// Ambil nama kota dari koordinat GPS
  static Future<String> getCity() async {
    try {
      final position = await getPosition();
      if (position == null) return "Lokasi tidak tersedia";

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) return "Lokasi tidak diketahui";

      final place = placemarks.first;

      // Ambil nama kota/kabupaten — fallback bertingkat
      final city = place.subAdministrativeArea   // "Kabupaten Cianjur"
          ?? place.administrativeArea             // "Jawa Barat"
          ?? place.locality                       // "Cianjur"
          ?? "Lokasi tidak diketahui";

      return city;
    } catch (e) {
      print("GEOCODING ERROR: $e");
      return "Lokasi tidak tersedia";
    }
  }
}