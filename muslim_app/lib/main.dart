import 'package:flutter/material.dart';
import 'package:muslim_app/view/home_page.dart';
import 'package:provider/provider.dart';
import 'package:muslim_app/provider/theme_provider.dart';
import 'package:muslim_app/service/notification_service.dart';
import 'view/splash_page.dart';
import 'viewmodel/shalat_view_model.dart';
import 'viewmodel/quran_view_model.dart';
import 'viewmodel/doa_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init(); // ← init notifikasi di sini

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ShalatViewModel()),
        ChangeNotifierProvider(create: (_) => QuranViewModel()),
        ChangeNotifierProvider(create: (_) => DoaViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,

      // ── LIGHT MODE ──────────────────────────────────────────────────────
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF0F4F0),
        primaryColor: const Color(0xFF1B4332),
        cardColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF1B4332)),
      ),

      // ── DARK MODE ───────────────────────────────────────────────────────
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F1F17),
        primaryColor: const Color(0xFF52B788),
        cardColor: const Color(0xFF1A2E22),
        iconTheme: const IconThemeData(color: Color(0xFF74C69D)),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF52B788),
          surface: Color(0xFF1A2E22),
        ),
      ),

      home: const SplashPage(),
    );
  }
}