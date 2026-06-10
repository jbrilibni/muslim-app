import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      body: SafeArea(
        child: Column(
          children: [

            /// 🔥 HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1B4332),
                    Color(0xFF52B788),
                  ],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "Tentang Aplikasi",
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 🔥 CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [

                    /// 🕌 HERO
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: _cardStyle(),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF1B4332).withOpacity(0.1),
                            ),
                            child: const Icon(
                              Icons.mosque,
                              size: 40,
                              color: Color(0xFF1B4332),
                            ),
                          ),
                          const SizedBox(height: 15),

                          Text(
                            "Aplikasi Muslim",
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            "Aplikasi ini membantu umat Muslim dalam melihat jadwal shalat, membaca Al-Qur'an digital, dan membaca doa harian.",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// 🧩 FITUR
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: _cardStyle(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Fitur Utama",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 15),

                          _feature(Icons.access_time, "Jadwal Shalat"),
                          _feature(Icons.menu_book, "Al-Qur'an Digital"),
                          _feature(Icons.favorite, "Doa Harian"),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// 🎯 TUJUAN
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: _cardStyle(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Tujuan Aplikasi",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),

                          Text(
                            "Aplikasi ini dibuat untuk memudahkan umat Muslim dalam menjalankan ibadah sehari-hari secara praktis dan modern.",
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// 👤 DEVELOPER (CLEAN VERSION)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: _cardStyle(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            "Developer",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              const Icon(Icons.person,
                                  size: 18, color: Color(0xFF1B4332)),
                              const SizedBox(width: 10),
                              Text(
                                "Jibril",
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          Text(
                            "Siswa SMK RPL (kelas 11), sedang mempersiapkan PKL.",
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.grey[700],
                            ),
                          ),

                          const SizedBox(height: 12),

                          GestureDetector(
                            onTap: () async {
                              final url = Uri.parse("https://instagram.com/jiayyv_");
                              if (await canLaunchUrl(url)) {
                                await launchUrl(
                                  url,
                                  mode: LaunchMode.externalApplication,
                                );
                              }
                            },
                            child: Row(
                              children: [
                                const Icon(Icons.camera_alt,
                                    size: 18, color: Color(0xFFE1306C)),
                                const SizedBox(width: 8),
                                Text(
                                  "@jiayyv_",
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFFE1306C),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// VERSION
                    Text(
                      "Versi 1.0",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// CARD STYLE
  BoxDecoration _cardStyle() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(25),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 5),
        )
      ],
    );
  }

  /// FEATURE
  Widget _feature(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1B4332)),
          const SizedBox(width: 10),
          Text(text, style: GoogleFonts.poppins()),
        ],
      ),
    );
  }
}