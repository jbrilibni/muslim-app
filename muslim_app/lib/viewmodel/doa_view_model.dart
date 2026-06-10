import 'package:flutter/material.dart';
import '../model/doa_model.dart';
import '../repository/doa_repository.dart';

class DoaViewModel extends ChangeNotifier {
  final DoaRepository _repo = DoaRepository();

  List<DoaModel> doaList = [];
  bool isLoading = false;
  String errorMessage = '';

  Future<void> getDoa() async {
    try {
      isLoading = true;
      errorMessage = '';
      notifyListeners();

      doaList = await _repo.fetchDoa();
    } catch (e) {
      errorMessage = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }
}
