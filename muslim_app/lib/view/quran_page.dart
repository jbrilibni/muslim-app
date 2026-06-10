import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../viewmodel/quran_view_model.dart';
import 'quran_detail_page.dart';

class QuranPage extends StatefulWidget {
  const QuranPage({super.key});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  String search = "";
  final TextEditingController _searchController = TextEditingController();

  int?    _lastNomor;
  String? _lastNama;

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<QuranViewModel>(context, listen: false).getSurat());
    _loadLastRead();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _lastNomor = prefs.getInt('last_nomor');
      _lastNama  = prefs.getString('last_nama');
    });
  }

  Future<void> _saveLastRead(int nomor, String nama) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_nomor', nomor);
    await prefs.setString('last_nama', nama);
    setState(() {
      _lastNomor = nomor;
      _lastNama  = nama;
    });
  }

  void _goToDetail(int nomor, String nama) {
    _saveLastRead(nomor, nama);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuranDetailPage(nomor: nomor)),
    ).then((_) => _loadLastRead());
  }

  // ── HEADER ────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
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
          // Teks Arab dekoratif
          Positioned(
            top: 16, right: 20,
            child: Text(
              "القرآن",
              style: GoogleFonts.amiri(
                fontSize: 44,
                color: Colors.white.withOpacity(0.08),
                height: 1,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 22),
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
                        "Al-Qur'an",
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        "114 Surat • 6.236 Ayat",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.55),
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Search bar
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.2), width: 1),
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: GoogleFonts.poppins(
                              color: Colors.white, fontSize: 13),
                          onChanged: (v) => setState(() => search = v),
                          decoration: InputDecoration(
                            hintText: "Cari surat...",
                            hintStyle: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 13,
                            ),
                            prefixIcon: const Icon(Icons.search_rounded,
                                color: Colors.white54, size: 20),
                            suffixIcon: search.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded,
                                        color: Colors.white54, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => search = "");
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Card terakhir dibaca
                      if (_lastNomor != null)
                        GestureDetector(
                          onTap: () =>
                              _goToDetail(_lastNomor!, _lastNama ?? ""),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.11),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.18),
                                  width: 1),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40, height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF74C69D)
                                        .withOpacity(0.25),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.menu_book_rounded,
                                      color: Color(0xFF74C69D), size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "TERAKHIR DIBACA",
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              Colors.white.withOpacity(0.5),
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      Text(
                                        _lastNama ?? "",
                                        style: GoogleFonts.poppins(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF74C69D)
                                        .withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: const Color(0xFF74C69D)
                                            .withOpacity(0.4),
                                        width: 1),
                                  ),
                                  child: Text(
                                    "Lanjut ›",
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF74C69D),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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

  // ── SURAT ITEM ────────────────────────────────────────────────────────────
  Widget _buildSuratItem(dynamic surat) {
    return GestureDetector(
      onTap: () => _goToDetail(surat.nomor, surat.namaLatin),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Nomor — pakai surat.nomor (sama seperti script lama)
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                child: Text(
                  surat.nomor.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Info — pakai surat.namaLatin, surat.arti, surat.jumlahAyat
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surat.namaLatin,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A2E22),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${surat.arti} • ${surat.jumlahAyat} Ayat",
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF9BB5A3),
                    ),
                  ),
                ],
              ),
            ),

            // Nama Arab — pakai surat.namaLatin (sama seperti script lama)
            Text(
              surat.namaLatin,
              style: GoogleFonts.amiri(
                fontSize: 22,
                color: const Color(0xFF2D6A4F),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<QuranViewModel>(context);

    final filtered = vm.suratList.where((s) {
      return s.namaLatin.toLowerCase().contains(search.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F0),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            // Section label
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "DAFTAR SURAT",
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6B8F71),
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    "${filtered.length} surat",
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF9BB5A3),
                    ),
                  ),
                ],
              ),
            ),

            // List
            Expanded(
              child: vm.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF1B4332)))
                  : filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.search_off_rounded,
                                  size: 48, color: Color(0xFF9BB5A3)),
                              const SizedBox(height: 8),
                              Text(
                                "Surat tidak ditemukan",
                                style: GoogleFonts.poppins(
                                    color: const Color(0xFF9BB5A3)),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 20),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) =>
                              _buildSuratItem(filtered[i]),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}