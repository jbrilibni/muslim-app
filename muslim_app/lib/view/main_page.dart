import 'package:flutter/material.dart';
import 'menu_page.dart';
import 'quran_page.dart';
import 'doa_page.dart';
import 'kiblat_page.dart';
import 'profile_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int index = 0;

  // Urutan halaman: Home, Quran, Doa, Kiblat, Profil
  final pages = const [
    MenuPage(),
    QuranPage(),
    DoaPage(),
    KiblatPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // extendBody memungkinkan konten meluas ke bawah navbar yang melayang
      extendBody: true,
      body: IndexedStack(
        index: index,
        children: pages,
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  /// Widget untuk membangun Bottom Navigation Bar yang "Pro"
  Widget _buildBottomBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 25), // Memberi jarak agar melayang
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B4332).withOpacity(0.15),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BottomNavigationBar(
          currentIndex: index,
          onTap: (i) => setState(() => index = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF1B4332),
          unselectedItemColor: Colors.grey.withOpacity(0.5),
          showSelectedLabels: true,
          showUnselectedLabels: false, // Sembunyikan label tidak aktif agar clean
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
          elevation: 0,
          items: [
            _buildBarItem(Icons.home_rounded, "Home", 0),
            _buildBarItem(Icons.menu_book_rounded, "Quran", 1),
            _buildBarItem(Icons.volunteer_activism_rounded, "Doa", 2),
            _buildBarItem(Icons.explore_rounded, "Kiblat", 3),
            _buildBarItem(Icons.person_rounded, "Profil", 4),
          ],
        ),
      ),
    );
  }

  /// Helper untuk membuat item dengan efek highlight lingkaran
  BottomNavigationBarItem _buildBarItem(IconData icon, String label, int itemIndex) {
    bool isSelected = index == itemIndex;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected 
              ? const Color(0xFF1B4332).withOpacity(0.1) 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(
          icon,
          size: 26,
        ),
      ),
      label: label,
    );
  }
}