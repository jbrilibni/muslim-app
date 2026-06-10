import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/shalat_schedule_response.dart';

class ShalatRepository {
  Future<ShalatScheduleResponse> fetchTodaySchedule(int cityId) async {
    final now = DateTime.now();
    final year = now.year;
    // API MyQuran butuh format bulan 2 digit (misal: 02)
    final month = now.month.toString().padLeft(2, '0'); 
    // Format tanggal yang dicari (misal: "10/02/2026")
    final todayString = "${now.day.toString().padLeft(2, '0')}/$month/$year";

    final url = 'https://api.myquran.com/v2/sholat/jadwal/$cityId/$year/$month';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonBody = json.decode(response.body);
        final List jadwalList = jsonBody['data']['jadwal'];

        // Mencari data yang mengandung string tanggal hari ini
        final todayData = jadwalList.firstWhere(
          (e) => e['date'].toString() == todayString || e['tanggal'].toString().contains(todayString),
          orElse: () => throw Exception('Jadwal untuk tanggal $todayString tidak ditemukan'),
        );

        return ShalatScheduleResponse.fromJson(todayData);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal mengambil jadwal: $e');
    }
  }
}