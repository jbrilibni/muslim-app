import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:muslim_app/service/api_service.dart';
import 'package:muslim_app/service/location_service.dart';
import 'package:muslim_app/view/kiblat_page.dart';
import 'package:muslim_app/widget/custom_page.dart';
import 'package:muslim_app/view/kiblat_page.dart';
import 'package:muslim_app/view/doa_page.dart';
import 'package:muslim_app/view/quran_page.dart';
import 'package:muslim_app/view/shalat_page.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  Map<String, dynamic>? jadwal;
  bool isLoading = true;
  Timer? timer;
  String city = "Memuat lokasi...";

  // ── Method asli tidak diubah sama sekali ─────────────────────────────────

  @override
  void initState() {
    super.initState();
    fetchData();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void fetchData() async {
    try {
      final results = await Future.wait([
        ApiService.getJadwalShalat(),
        LocationService.getCity().catchError((_) => "Indonesia"),
      ]);
      if (!mounted) return;
      setState(() {
        jadwal = results[0] as Map<String, dynamic>?;
        city   = results[1] as String;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  bool isBefore(TimeOfDay now, String time) {
    final t = time.split(":");
    return now.hour < int.parse(t[0]) ||
        (now.hour == int.parse(t[0]) && now.minute < int.parse(t[1]));
  }

  String getCurrentPrayer(Map j) {
    final now = TimeOfDay.now();
    if (isBefore(now, j["subuh"]))   return "Subuh";
    if (isBefore(now, j["dzuhur"]))  return "Dzuhur";
    if (isBefore(now, j["ashar"]))   return "Ashar";
    if (isBefore(now, j["maghrib"])) return "Maghrib";
    if (isBefore(now, j["isya"]))    return "Isya";
    return "Subuh (Besok)";
  }

  String getNextPrayer(Map j) {
    final now = TimeOfDay.now();
    if (isBefore(now, j["subuh"]))   return "subuh";
    if (isBefore(now, j["dzuhur"]))  return "dzuhur";
    if (isBefore(now, j["ashar"]))   return "ashar";
    if (isBefore(now, j["maghrib"])) return "maghrib";
    if (isBefore(now, j["isya"]))    return "isya";
    return "subuh";
  }

  String getCountdown(Map j) {
    final now  = DateTime.now();
    String next = getNextPrayer(j);
    List time  = j[next].split(":");
    DateTime target = DateTime(
      now.year, now.month, now.day,
      int.parse(time[0]), int.parse(time[1]),
    );
    if (target.isBefore(now)) target = target.add(const Duration(days: 1));
    Duration diff = target.difference(now);
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(diff.inHours)}:${two(diff.inMinutes % 60)}:${two(diff.inSeconds % 60)}";
  }

  String getPrayerTime(Map j) {
    String current = getCurrentPrayer(j).toLowerCase();
    if (current.contains("subuh"))   return j["subuh"];
    if (current.contains("dzuhur"))  return j["dzuhur"];
    if (current.contains("ashar"))   return j["ashar"];
    if (current.contains("maghrib")) return j["maghrib"];
    if (current.contains("isya"))    return j["isya"];
    return j["subuh"];
  }

  String getGreeting() {
    int hour = DateTime.now().hour;
    if (hour < 12) return "Selamat Pagi";
    if (hour < 15) return "Selamat Siang";
    if (hour < 18) return "Selamat Sore";
    return "Selamat Malam";
  }

  // ── Helpers tambahan (tidak ubah logic) ──────────────────────────────────

  String _getGreetingEmoji() {
    int hour = DateTime.now().hour;
    if (hour < 12) return "🌤️";
    if (hour < 15) return "☀️";
    if (hour < 18) return "🌇";
    return "🌙";
  }

  String _getTodayDate() {
    const hari  = ["Senin","Selasa","Rabu","Kamis","Jumat","Sabtu","Minggu"];
    const bulan = ["Jan","Feb","Mar","Apr","Mei","Jun",
                   "Jul","Agu","Sep","Okt","Nov","Des"];
    final now = DateTime.now();
    return "${hari[now.weekday - 1]}, ${now.day} ${bulan[now.month - 1]} ${now.year}";
  }

  // ── UI ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFEDF6F0), Color(0xFFD8F3DC)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Orb kanan atas
          Positioned(
            top: -60, right: -40,
            child: Container(
              height: 180, width: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF52B788).withOpacity(0.18),
              ),
            ),
          ),

          // Orb kiri bawah
          Positioned(
            bottom: -80, left: -50,
            child: Container(
              height: 220, width: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1B4332).withOpacity(0.12),
              ),
            ),
          ),

          // Icon masjid dekoratif
          Positioned(
            top: 100, right: -20,
            child: Opacity(
              opacity: 0.05,
              child: const Icon(Icons.mosque, size: 200, color: Colors.black),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── TOP BAR ──────────────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "${getGreeting()} ",
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(_getGreetingEmoji(),
                                  style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Ibing 👋",
                            style: GoogleFonts.poppins(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1B4332),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1B4332), Color(0xFF52B788)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1B4332).withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.person_rounded,
                            color: Colors.white, size: 22),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── DATE STRIP (otomatis dari DateTime.now()) ─────────────
                  Row(
                    children: [
                      _dateChip(_getTodayDate(), const Color(0xFF1B4332)),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── PRAYER CARD ───────────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0D3320),
                          Color(0xFF1B4332),
                          Color(0xFF2D6A4F),
                        ],
                        stops: [0.0, 0.5, 1.0],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1B4332).withOpacity(0.4),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                      border: Border.all(
                          color: Colors.white.withOpacity(0.12), width: 1),
                    ),
                    child: (isLoading || jadwal == null)
                        ? const SizedBox(
                            height: 140,
                            child: Center(
                              child: CircularProgressIndicator(
                                  color: Colors.white),
                            ),
                          )
                        : Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Orb dekoratif dalam card
                              Positioned(
                                top: -30, right: -30,
                                child: Container(
                                  width: 130, height: 130,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white.withOpacity(0.07),
                                        width: 28),
                                  ),
                                ),
                              ),

                              // Gambar masjid
                              Positioned(
                                right: -5, bottom: -10,
                                child: Opacity(
                                  opacity: 0.35,
                                  child: Image.asset(
                                    "assets/mosque.png",
                                    height: 160,
                                  ),
                                ),
                              ),

                              // Konten card
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Lokasi (dari LocationService — method asli)
                                  Row(
                                    children: [
                                      Container(
                                        width: 6, height: 6,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Color(0xFF74C69D),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        city,
                                        style: GoogleFonts.poppins(
                                          color: Colors.white70,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 14),

                                  // Jam waktu shalat (getPrayerTime — method asli)
                                  Text(
                                    getPrayerTime(jadwal!),
                                    style: GoogleFonts.poppins(
                                      fontSize: 52,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: -2,
                                      height: 1,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  // Nama shalat (getCurrentPrayer — method asli)
                                  Row(
                                    children: [
                                      Text(
                                        getCurrentPrayer(jadwal!),
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF74C69D)
                                              .withOpacity(0.2),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                              color: const Color(0xFF74C69D)
                                                  .withOpacity(0.4)),
                                        ),
                                        child: Text(
                                          "Waktu berikutnya",
                                          style: GoogleFonts.poppins(
                                            color: const Color(0xFF74C69D),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  // Countdown (getCountdown — method asli)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          color:
                                              Colors.white.withOpacity(0.18),
                                          width: 1),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.timer_outlined,
                                            color: Colors.white70, size: 14),
                                        const SizedBox(width: 6),
                                        Text(
                                          "Next in  ${getCountdown(jadwal!)}",
                                          style: GoogleFonts.poppins(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),

                  const SizedBox(height: 28),

                  // ── SECTION LABEL ─────────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Menu Utama",
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1B4332),
                        ),
                      ),
                      Text(
                        "4 fitur",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── GRID MENU ─────────────────────────────────────────────
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.1,
                    children: [
                      _menuItem(
                        context, "Al-Qur'an",
                        Icons.menu_book_rounded,
                        const Color(0xFF3A86FF),
                        const QuranPage(),
                      ),
                      _menuItem(
                        context, "Doa Harian",
                        Icons.volunteer_activism_rounded,
                        const Color(0xFFFF7B54),
                        const DoaPage(),
                      ),
                      _menuItem(
                        context, "Jadwal Shalat",
                        Icons.access_time_rounded,
                        const Color(0xFF8338EC),
                        const ShalatPage(),
                      ),
                      _menuItem(
                        context, "Arah Kiblat",
                        Icons.explore_rounded,
                        const Color(0xFF2DC653),
                        const KiblatPage(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── DATE CHIP ─────────────────────────────────────────────────────────────
  Widget _dateChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today_rounded, size: 12, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ── MENU ITEM (logic Navigator asli dipertahankan) ────────────────────────
  Widget _menuItem(BuildContext context, String title,
      IconData icon, Color color, Widget page) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.push(context, SmoothPageRoute(page: page)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 58, height: 58,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withOpacity(0.15),
                    color.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, size: 28, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A2E22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}