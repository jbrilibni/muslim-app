import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodel/shalat_view_model.dart';

class ShalatPage extends StatefulWidget {
  const ShalatPage({super.key});

  @override
  State<ShalatPage> createState() => _ShalatPageState();
}

class _ShalatPageState extends State<ShalatPage> {
  final int cityId = 1206;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        context.read<ShalatViewModel>().fetchTodaySchedule(cityId));

    // Timer update tiap detik — untuk countdown & highlight otomatis
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ── LOGIKA WAKTU OTOMATIS ─────────────────────────────────────────────────

  /// Semua waktu shalat dalam urutan (nama tampil, key map, emoji, subtitle)
  static const _prayerOrder = [
    ("Imsak",   "imsak",   "🌙", "Batas sahur"),
    ("Subuh",   "subuh",   "🌅", "Fajar shadiq"),
    ("Terbit",  "terbit",  "☀️", "Matahari terbit"),
    ("Dhuha",   "dhuha",   "🌤️", "Shalat sunnah"),
    ("Dzuhur",  "dzuhur",  "🕛", "Tengah hari"),
    ("Ashar",   "ashar",   "🕓", "Sore hari"),
    ("Maghrib", "maghrib", "🌇", "Matahari terbenam"),
    ("Isya",    "isya",    "🌃", "Malam"),
  ];

  /// Parse "HH:mm" → DateTime hari ini
  DateTime _parseTime(String hhmm) {
    final parts = hhmm.split(":");
    final now = DateTime.now();
    return DateTime(
        now.year, now.month, now.day,
        int.parse(parts[0]), int.parse(parts[1]));
  }

  /// Ambil waktu dari jadwal berdasarkan key
  String _getTime(dynamic jadwal, String key) {
    switch (key) {
      case "imsak":   return jadwal.imsak;
      case "subuh":   return jadwal.subuh;
      case "terbit":  return jadwal.terbit;
      case "dhuha":   return jadwal.dhuha;
      case "dzuhur":  return jadwal.dzuhur;
      case "ashar":   return jadwal.ashar;
      case "maghrib": return jadwal.maghrib;
      case "isya":    return jadwal.isya;
      default:        return "--:--";
    }
  }

  /// Index waktu berikutnya (yang belum lewat)
  int _nextIndex(dynamic jadwal) {
    final now = DateTime.now();
    for (int i = 0; i < _prayerOrder.length; i++) {
      final t = _parseTime(_getTime(jadwal, _prayerOrder[i].$2));
      if (now.isBefore(t)) return i;
    }
    return 0; // lewat Isya → Imsak besok
  }

  /// Countdown string ke waktu berikutnya
  String _countdown(dynamic jadwal) {
    final now = DateTime.now();
    final idx = _nextIndex(jadwal);
    var target = _parseTime(_getTime(jadwal, _prayerOrder[idx].$2));
    if (target.isBefore(now)) target = target.add(const Duration(days: 1));
    final diff = target.difference(now);
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(diff.inHours)}:${two(diff.inMinutes % 60)}:${two(diff.inSeconds % 60)}";
  }

  // ── ITEM LIST ─────────────────────────────────────────────────────────────
  Widget _buildItem({
    required String title,
    required String time,
    required String subtitle,
    required String emoji,
    bool isNext = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        gradient: isNext
            ? const LinearGradient(
                colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
            : null,
        color: isNext ? null : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isNext
                ? const Color(0xFF1B4332).withOpacity(0.3)
                : Colors.black.withOpacity(0.04),
            blurRadius: isNext ? 16 : 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Emoji icon
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: isNext
                  ? Colors.white.withOpacity(0.15)
                  : const Color(0xFFF0F7F4),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 13),

          // Nama + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isNext ? Colors.white : const Color(0xFF1A2E22),
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: isNext
                        ? Colors.white.withOpacity(0.55)
                        : const Color(0xFF9BB5A3),
                  ),
                ),
              ],
            ),
          ),

          // Waktu + badge "Berikutnya"
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isNext
                      ? const Color(0xFF74C69D)
                      : const Color(0xFF1B4332),
                ),
              ),
              if (isNext)
                Container(
                  margin: const EdgeInsets.only(top: 3),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF74C69D).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFF74C69D).withOpacity(0.4)),
                  ),
                  child: Text(
                    "Berikutnya",
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF74C69D),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────────────────
  Widget _buildHeader(dynamic jadwal, String tanggal) {
    final idx         = _nextIndex(jadwal);
    final nextName    = _prayerOrder[idx].$1;
    final nextTime    = _getTime(jadwal, _prayerOrder[idx].$2);
    final countdown   = _countdown(jadwal);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0D3320),
            Color(0xFF1B4332),
            Color(0xFF2D6A4F),
            Color(0xFF40916C),
          ],
          stops: [0.0, 0.35, 0.7, 1.0],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        children: [
          // Ornamen lingkaran kanan atas
          Positioned(
            top: -50, right: -50,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withOpacity(0.07), width: 35),
              ),
            ),
          ),
          // Ornamen lingkaran kiri bawah
          Positioned(
            bottom: -30, left: -30,
            child: Container(
              width: 130, height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withOpacity(0.05), width: 25),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.12),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.18), width: 1),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 16),
                  ),
                ),

                const SizedBox(height: 4),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // Judul
                      Text(
                        "Jadwal Shalat",
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Lokasi
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded,
                              color: Color(0xFF74C69D), size: 14),
                          const SizedBox(width: 4),
                          Text(
                            "Kabupaten Cianjur, Jawa Barat",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFFB7E4C7),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Chip tanggal
                      Wrap(
                        spacing: 8,
                        children: [
                          _dateChip(tanggal),
                          _dateChip("26 Syawal 1447 H"),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // ── CARD SHALAT BERIKUTNYA — OTOMATIS ────────────────
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.18), width: 1),
                        ),
                        child: Row(
                          children: [
                            // Kiri: nama & countdown
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "SHALAT BERIKUTNYA",
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withOpacity(0.5),
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Nama otomatis dari _nextIndex
                                  Text(
                                    nextName,
                                    style: GoogleFonts.poppins(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  // Countdown otomatis tiap detik
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF74C69D)
                                          .withOpacity(0.18),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          color: const Color(0xFF74C69D)
                                              .withOpacity(0.35),
                                          width: 1),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.timer_outlined,
                                            color: Color(0xFF74C69D),
                                            size: 12),
                                        const SizedBox(width: 5),
                                        Text(
                                          countdown,  // ← update tiap detik
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF74C69D),
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Kanan: jam waktu shalat otomatis
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  nextTime,  // ← waktu otomatis
                                  style: GoogleFonts.poppins(
                                    fontSize: 32,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF74C69D),
                                    letterSpacing: -1,
                                  ),
                                ),
                                Text(
                                  "Waktu lokal",
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: Colors.white.withOpacity(0.4),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5, height: 5,
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: Color(0xFF52B788)),
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: GoogleFonts.poppins(
                fontSize: 11, color: Colors.white.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }

  // ── BUILD ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShalatViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F0),
      body: SafeArea(
        child: vm.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF1B4332)))
            : vm.error != null
                ? Center(child: Text("Error: ${vm.error}"))
                : vm.jadwal == null
                    ? const Center(child: Text("Data tidak tersedia"))
                    : Column(
                        children: [
                          // Header dengan data jadwal langsung
                          _buildHeader(vm.jadwal!, vm.jadwal!.tanggal),

                          // Section label
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "JADWAL HARI INI",
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF6B8F71),
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                Text(
                                  "8 waktu",
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: const Color(0xFF9BB5A3),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // List — isNext otomatis dari _nextIndex
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.only(bottom: 20),
                              children: List.generate(
                                _prayerOrder.length,
                                (i) {
                                  final p    = _prayerOrder[i];
                                  final time = _getTime(vm.jadwal!, p.$2);
                                  final isNext = i == _nextIndex(vm.jadwal!);
                                  return _buildItem(
                                    title:    p.$1,
                                    time:     time,
                                    subtitle: isNext ? "Shalat berikutnya" : p.$4,
                                    emoji:    p.$3,
                                    isNext:   isNext,
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
      ),
    );
  }
}