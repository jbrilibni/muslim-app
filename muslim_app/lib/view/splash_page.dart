import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'main_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;

  late Animation<double> _fade;
  late Animation<double> _scale;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    // 🎬 MAIN ANIMATION
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _mainController, curve: Curves.easeIn),
    );

    _scale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(parent: _mainController, curve: Curves.easeOutBack),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _mainController, curve: Curves.easeOutCubic),
    );

    // 💓 PULSE EFFECT
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _mainController.forward();

    // ⏭ NAVIGATION
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 900),
          pageBuilder: (_, __, ___) => const MainPage(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          // 🌌 BACKGROUND GRADIENT CINEMATIC
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF071A12),
                  Color(0xFF0D3320),
                  Color(0xFF1B4332),
                  Color(0xFF2D6A4F),
                ],
              ),
            ),
          ),

          // 🌙 FLOATING GLOW ORBS
          Positioned(
            top: -80,
            right: -60,
            child: _glowOrb(180),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: _glowOrb(220),
          ),

          // 🌫 BLUR LAYER (cinematic depth)
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
            child: Container(color: Colors.transparent),
          ),

          // 💫 CONTENT
          Center(
            child: AnimatedBuilder(
              animation: _mainController,
              builder: (context, child) {
                return Opacity(
                  opacity: _fade.value,
                  child: SlideTransition(
                    position: _slide,
                    child: Transform.scale(
                      scale: _scale.value,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          // 🕌 ICON WITH PULSE GLOW
                          Stack(
                            alignment: Alignment.center,
                            children: [

                              // halo pulse
                              AnimatedBuilder(
                                animation: _pulseController,
                                builder: (_, __) {
                                  return Container(
                                    width: 140 * _pulseController.value + 120,
                                    height: 140 * _pulseController.value + 120,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.05),
                                    ),
                                  );
                                },
                              ),

                              // icon container
                              Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.12),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.25),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 30,
                                      offset: const Offset(0, 10),
                                    )
                                  ],
                                ),
                                child: const Icon(
                                  Icons.mosque_rounded,
                                  size: 55,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 25),

                          // 🏷 TITLE
                          const Text(
                            "Muslim App",
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.8,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // 🌙 ARABIC TEXT
                          Text(
                            "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيم",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white.withOpacity(0.75),
                              fontStyle: FontStyle.italic,
                            ),
                          ),

                          const SizedBox(height: 6),

                          // ✨ SUBTITLE
                          Text(
                            "Belajar • Ibadah • Berkah",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.6),
                            ),
                          ),

                          const SizedBox(height: 35),

                          // 🔄 LOADING DOTS (modern minimal)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (i) {
                              return AnimatedBuilder(
                                animation: _pulseController,
                                builder: (_, __) {
                                  double offset = (_pulseController.value + i * 0.2) % 1;
                                  return Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.3 + offset * 0.5),
                                      shape: BoxShape.circle,
                                    ),
                                  );
                                },
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 🌟 glow orb widget
  Widget _glowOrb(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}