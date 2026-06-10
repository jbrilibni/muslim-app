import 'package:flutter/material.dart';
import '../model/shalat_schedule_response.dart';
import '../repository/shalat_repository.dart';

class ShalatViewModel extends ChangeNotifier {
  final ShalatRepository _repo = ShalatRepository();

  ShalatScheduleResponse? jadwal;
  bool isLoading = false;
  String? error;

  Future<void> fetchTodaySchedule(int cityId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      jadwal = await _repo.fetchTodaySchedule(cityId);
    } catch (e) {
      error = e.toString();
      jadwal = null;
    }

    isLoading = false;
    notifyListeners();
  }
}
