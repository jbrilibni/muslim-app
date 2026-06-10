import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class QuranDetailPage extends StatefulWidget {
  final int nomor;
  const QuranDetailPage({super.key, required this.nomor});

  @override
  State<QuranDetailPage> createState() => _QuranDetailPageState();
}

class _QuranDetailPageState extends State<QuranDetailPage> {
  Map<String, dynamic>? data;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  // ── fetchDetail — SAMA PERSIS seperti script asli ────────────────────────
  Future<void> fetchDetail() async {
    final response = await http.get(
      Uri.parse('https://equran.id/api/v2/surat/${widget.nomor}'),
    );
    if (response.statusCode == 200) {
      setState(() {
        data = json.decode(response.body)['data'];
        isLoading = false;
      });
    }
  }

  // ── HEADER ────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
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
          // Nama Latin sebagai dekorasi — pakai data['namaLatin']
          Positioned(
            top: 20, right: 20,
            child: Text(
              data!['namaLatin'],
              style: GoogleFonts.amiri(
                fontSize: 36,
                color: Colors.white.withOpacity(0.08),
                height: 1,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                      // data['namaLatin'] — sama seperti script asli
                      Text(
                        data!['namaLatin'],
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // data['arti'] — sama seperti script asli
                      Text(
                        data!['arti'],
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.65),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Chip jumlah ayat — pakai data['ayat'].length
                      _dateChip("${data!['ayat'].length} Ayat"),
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
        border:
            Border.all(color: Colors.white.withOpacity(0.15), width: 1),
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

  // ── AYAT ITEM — pakai ayat['nomorAyat'], ayat['teksArab'],
  //               ayat['teksLatin'], ayat['teksIndonesia']
  //               SAMA PERSIS seperti script asli ──────────────────────────
  Widget _buildAyatItem(Map<String, dynamic> ayat) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Nomor ayat — ayat['nomorAyat']
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    ayat['nomorAyat'].toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Teks Arab — ayat['teksArab']
          Text(
            ayat['teksArab'],
            textAlign: TextAlign.right,
            style: GoogleFonts.amiri(fontSize: 28, height: 1.8),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: Colors.grey.withOpacity(0.15), thickness: 1),
          ),

          // Latin — ayat['teksLatin']
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              ayat['teksLatin'],
              style: GoogleFonts.poppins(
                fontStyle: FontStyle.italic,
                fontSize: 13,
                color: Colors.grey[600],
                height: 1.6,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Terjemahan — ayat['teksIndonesia']
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              ayat['teksIndonesia'],
              style: GoogleFonts.poppins(
                fontSize: 13,
                height: 1.6,
                color: const Color(0xFF1A2E22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F0),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF1B4332)))
            : Column(
                children: [
                  _buildHeader(context),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: Row(
                      children: [
                        Text(
                          "AYAT",
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B8F71),
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "${data!['ayat'].length} ayat",
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF9BB5A3),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: data!['ayat'].length,
                      itemBuilder: (_, i) =>
                          _buildAyatItem(data!['ayat'][i]),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}