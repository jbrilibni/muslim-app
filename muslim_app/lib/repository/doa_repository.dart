import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/doa_model.dart';

class DoaRepository {
  Future<List<DoaModel>> fetchDoa() async {
    final response =
        await http.get(Uri.parse("https://doa-doa-api-ahmadramadhan.fly.dev/api"));

    if (response.statusCode == 200) {
      final List data = json.decode(response.body); // LANGSUNG LIST
      return data.map((e) => DoaModel.fromJson(e)).toList();
    } else {
      throw Exception("Gagal mengambil data doa");
    }
  }
}
