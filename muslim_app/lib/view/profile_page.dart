import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../provider/theme_provider.dart';
import 'about_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool notif = true;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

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

                  Text(
                    "Profil",
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    "Kelola informasi dan pengaturan akun Anda",
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [

                    /// 👤 PROFILE CARD
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: _card(context),
                      child: Row(
                        children: [

                          CircleAvatar(
                            radius: 30,
                            backgroundColor:
                                const Color(0xFF1B4332).withOpacity(0.1),
                            child: const Icon(
                              Icons.person,
                              size: 30,
                              color: Color(0xFF1B4332),
                            ),
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Jibril",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Siswa SMK RPL Kelas 11",
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Icon(Icons.arrow_forward_ios, size: 16)
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// ⚙️ PENGATURAN
                    _sectionTitle("Pengaturan"),
                    const SizedBox(height: 10),

                    Container(
                      decoration: _card(context),
                      child: Column(
                        children: [

                          /// 🔔 NOTIF
                          _item(
                            context,
                            Icons.notifications,
                            "Notifikasi",
                            subtitle: "Pengingat waktu shalat",
                            trailing: Switch(
                              value: notif,
                              onChanged: (v) {
                                setState(() => notif = v);
                              },
                            ),
                          ),

                          _divider(),

                          /// 🌙 DARK MODE
                          _item(
                            context,
                            Icons.dark_mode,
                            "Mode Gelap",
                            subtitle: "Aktifkan tema gelap",
                            trailing: Switch(
                              value: themeProvider.isDark,
                              onChanged: (v) {
                                context.read<ThemeProvider>().toggleTheme(v);
                              },
                            ),
                          ),

                          _divider(),

                          /// 📍 LOKASI
                          _item(
                            context,
                            Icons.location_on,
                            "Lokasi",
                            subtitle: "Ambil lokasi otomatis",
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Lokasi diperbarui")),
                              );
                            },
                          ),

                          _divider(),

                          /// 🌐 BAHASA
                          _item(
                            context,
                            Icons.language,
                            "Bahasa",
                            subtitle: "Indonesia",
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("Pilih Bahasa"),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ListTile(
                                        title: const Text("Indonesia"),
                                        onTap: () =>
                                            Navigator.pop(context),
                                      ),
                                      ListTile(
                                        title: const Text("English"),
                                        onTap: () =>
                                            Navigator.pop(context),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// ℹ️ LAINNYA
                    _sectionTitle("Lainnya"),
                    const SizedBox(height: 10),

                    Container(
                      decoration: _card(context),
                      child: Column(
                        children: [
                          _item(
                            context,
                            Icons.info,
                            "Tentang Aplikasi",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AboutPage()),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// 🚪 LOGOUT
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Logout berhasil")),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: _card(context),
                        child: Center(
                          child: Text(
                            "Logout",
                            style: GoogleFonts.poppins(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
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

  /// CARD
  BoxDecoration _card(BuildContext context) {
    return BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 5),
        )
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String title, {
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: Theme.of(context).iconTheme.color,
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(),
      ),
      subtitle: subtitle != null
          ? Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500))
          : null,
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _divider() {
    return const Divider(height: 0);
  }
}