class ShalatScheduleResponse {
  final String tanggal;
  final String imsak;
  final String subuh;
  final String terbit;
  final String dhuha;
  final String dzuhur;
  final String ashar;
  final String maghrib;
  final String isya;

  ShalatScheduleResponse({
    required this.tanggal,
    required this.imsak,
    required this.subuh,
    required this.terbit,
    required this.dhuha,
    required this.dzuhur,
    required this.ashar,
    required this.maghrib,
    required this.isya,
  });

  factory ShalatScheduleResponse.fromJson(Map<String, dynamic> json) {
    return ShalatScheduleResponse(
      tanggal: json['tanggal'] ?? json['date'] ?? '-',
      imsak: json['imsak'] ?? '-',
      subuh: json['subuh'] ?? '-',
      terbit: json['terbit'] ?? '-',
      dhuha: json['dhuha'] ?? '-',
      dzuhur: json['dzuhur'] ?? '-',
      ashar: json['ashar'] ?? '-',
      maghrib: json['maghrib'] ?? '-',
      isya: json['isya'] ?? '-',
    );
  }
}
