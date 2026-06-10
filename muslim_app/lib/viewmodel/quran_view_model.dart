import 'package:flutter/material.dart';
import '../model/surat_quran_model.dart';
import '../repository/quran_repository.dart';

class QuranViewModel extends ChangeNotifier {
  final QuranRepository _repo = QuranRepository();
  List<Surat> suratList = [];
  bool isLoading = true;

  Future<void> getSurat() async {
    suratList = await _repo.fetchSurat();
    isLoading = false;
    notifyListeners();
  }
}
