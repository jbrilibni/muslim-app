import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/surat_quran_model.dart';

class QuranRepository {
  Future<List<Surat>> fetchSurat() async {
    final response =
        await http.get(Uri.parse('https://equran.id/api/v2/surat'));

    final data = json.decode(response.body);
    return List<Surat>.from(data['data'].map((x) => Surat.fromJson(x)));
  }
}
