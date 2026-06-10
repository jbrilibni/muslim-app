import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  static Future<Map<String, dynamic>?> getJadwalShalat() async {
    try {
      final now = DateTime.now();

      /// 🔥 ID CIANJUR
      String cityId = "1206";

      String url =
          "https://api.myquran.com/v2/sholat/jadwal/$cityId/${now.year}/${now.month}/${now.day}";

      print("URL: $url");

      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final j = data["data"]["jadwal"];

        return {
          "subuh": j["subuh"],
          "dzuhur": j["dzuhur"],
          "ashar": j["ashar"],
          "maghrib": j["maghrib"],
          "isya": j["isya"],
        };
      } else {
        print("API ERROR: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("ERROR API: $e");
      return null;
    }
  }
}