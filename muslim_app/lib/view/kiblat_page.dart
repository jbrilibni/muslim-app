import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';

class KiblatPage extends StatefulWidget {
  const KiblatPage({super.key});

  @override
  State<KiblatPage> createState() => _KiblatPageState();
}

class _KiblatPageState extends State<KiblatPage>
    with SingleTickerProviderStateMixin {
  // Koordinat Ka'bah
  static const double _kabahLat = 21.4225;
  static const double _kabahLng = 39.8262;

  double? _heading;        // arah kompas (0–360)
  double? _qiblaAngle;     // arah kiblat dari utara
  double? _userLat;
  String  _status = "Memuat lokasi...";
  bool    _loading = true;

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);


    _initLocation();
    _listenCompass();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // ── LOKASI ────────────────────────────────────────────────────────────────
  Future<void> _initLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _status  = "GPS tidak aktif. Aktifkan lokasi.";
          _loading = false;
        });
        return;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        setState(() {
          _status  = "Izin lokasi ditolak permanen.";
          _loading = false;
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _userLat    = pos.latitude;
        _qiblaAngle = _calculateQibla(pos.latitude, pos.longitude);
        _status     = "Lat: ${pos.latitude.toStringAsFixed(4)}, "
                      "Lng: ${pos.longitude.toStringAsFixed(4)}";
        _loading    = false;
      });
    } catch (e) {
      setState(() {
        _status  = "Gagal mendapatkan lokasi.";
        _loading = false;
      });
    }
  }

  // ── KOMPAS ────────────────────────────────────────────────────────────────
  void _listenCompass() {
    FlutterCompass.events?.listen((event) {
      if (mounted && event.heading != null) {
        setState(() => _heading = event.heading);
      }
    });
  }

  // ── HITUNG ARAH KIBLAT ────────────────────────────────────────────────────
  double _calculateQibla(double lat, double lng) {
    final userLat  = _toRad(lat);
    final userLng  = _toRad(lng);
    final kabahLat = _toRad(_kabahLat);
    final kabahLng = _toRad(_kabahLng);

    final dLng = kabahLng - userLng;

    final y = math.sin(dLng);
    final x = math.cos(userLat) * math.tan(kabahLat) -
               math.sin(userLat) * math.cos(dLng);

    double angle = math.atan2(y, x);
    angle = _toDeg(angle);
    return (angle + 360) % 360;
  }

  double _toRad(double deg) => deg * math.pi / 180;
  double _toDeg(double rad) => rad * 180 / math.pi;

  // ── APAKAH MENGHADAP KIBLAT ───────────────────────────────────────────────
  bool get _isFacingQibla {
    if (_heading == null || _qiblaAngle == null) return false;
    final diff = ((_heading! - _qiblaAngle!) % 360 + 360) % 360;
    return diff < 10 || diff > 350; // toleransi ±10°
  }

  // ── SUDUT ROTASI JARUM ────────────────────────────────────────────────────
  double get _needleRotation {
    if (_heading == null || _qiblaAngle == null) return 0;
    return _toRad(_qiblaAngle! - _heading!);
  }

  // ── BUILD ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F0),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF1B4332)))
                  : _userLat == null
                      ? _buildError()
                      : _buildCompass(),
            ),
          ],
        ),
      ),
    );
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
            top: 18, right: 22,
            child: Text(
              "الكعبة",
              style: GoogleFonts.amiri(
                fontSize: 36,
                color: Colors.white.withOpacity(0.08),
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
                      Text(
                        "Arah Kiblat",
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded,
                              color: Color(0xFF74C69D), size: 13),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _loading ? "Memuat lokasi..." : _status,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: Colors.white.withOpacity(0.6),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                      if (_qiblaAngle != null) ...[
                        const SizedBox(height: 8),
                        _infoChip(
                            "Kiblat: ${_qiblaAngle!.toStringAsFixed(1)}° dari Utara"),
                      ],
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

  Widget _infoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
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
          Text(text,
              style: GoogleFonts.poppins(
                  fontSize: 11, color: Colors.white.withOpacity(0.85))),
        ],
      ),
    );
  }

  // ── KOMPAS UI ─────────────────────────────────────────────────────────────
  Widget _buildCompass() {
    final facing = _isFacingQibla;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        children: [

          // Status menghadap kiblat
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: facing
                  ? const Color(0xFF1B4332)
                  : Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: (facing
                      ? const Color(0xFF1B4332)
                      : Colors.black).withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(facing ? "✅" : "🧭",
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Text(
                  facing
                      ? "Anda menghadap kiblat!"
                      : "Putar hingga menghadap kiblat",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: facing ? Colors.white : const Color(0xFF1A2E22),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 36),

          // Kompas
          SizedBox(
            width: 280, height: 280,
            child: Stack(
              alignment: Alignment.center,
              children: [

                // Ring luar
                Container(
                  width: 280, height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                ),

                // Ring tengah
                Container(
                  width: 240, height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF0F7F4),
                    border: Border.all(
                        color: const Color(0xFF1B4332).withOpacity(0.1),
                        width: 1.5),
                  ),
                ),

                // Label arah mata angin
                ..._buildCompassLabels(),

                // Jarum kiblat — rotate berdasarkan kompas
                if (_heading != null)
                  Transform.rotate(
                    angle: _needleRotation,
                    child: _buildNeedle(),
                  ),

                // Lingkaran tengah
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1B4332), Color(0xFF52B788)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1B4332).withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.mosque_rounded,
                      color: Colors.white, size: 22),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Info cards bawah
          Row(
            children: [
              Expanded(
                child: _infoCard(
                  icon: Icons.explore_rounded,
                  label: "Arah Kompas",
                  value: _heading != null
                      ? "${_heading!.toStringAsFixed(0)}°"
                      : "--",
                  color: const Color(0xFF3A86FF),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _infoCard(
                  icon: Icons.navigation_rounded,
                  label: "Arah Kiblat",
                  value: _qiblaAngle != null
                      ? "${_qiblaAngle!.toStringAsFixed(0)}°"
                      : "--",
                  color: const Color(0xFF1B4332),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Tombol refresh lokasi
          GestureDetector(
            onTap: () {
              setState(() {
                _loading    = true;
                _qiblaAngle = null;
                _userLat    = null;
                _status     = "Memuat ulang lokasi...";
              });
              _initLocation();
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.refresh_rounded,
                      color: Color(0xFF1B4332), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    "Perbarui Lokasi",
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1B4332),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── JARUM KOMPAS ──────────────────────────────────────────────────────────
  Widget _buildNeedle() {
    return SizedBox(
      width: 200, height: 200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ujung atas (arah kiblat) — hijau
          CustomPaint(
            size: const Size(16, 80),
            painter: _NeedlePainter(color: const Color(0xFF1B4332)),
          ),
          const SizedBox(height: 48), // space untuk lingkaran tengah
          // Ujung bawah — abu
          CustomPaint(
            size: const Size(16, 80),
            painter: _NeedlePainter(
                color: Colors.grey.shade300, flip: true),
          ),
        ],
      ),
    );
  }

  // ── LABEL ARAH MATA ANGIN ─────────────────────────────────────────────────
  List<Widget> _buildCompassLabels() {
    const labels = [
      ("U", 0.0,   Alignment(0, -0.88)),
      ("T", 90.0,  Alignment(0.88, 0)),
      ("S", 180.0, Alignment(0, 0.88)),
      ("B", 270.0, Alignment(-0.88, 0)),
    ];

    return labels.map((l) {
      final isNorth = l.$1 == "U";
      return Align(
        alignment: l.$3,
        child: Text(
          l.$1,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isNorth
                ? const Color(0xFF1B4332)
                : Colors.grey.shade500,
          ),
        ),
      );
    }).toList();
  }

  // ── INFO CARD ─────────────────────────────────────────────────────────────
  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 10, color: Colors.grey.shade500)),
              Text(value,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color,
                  )),
            ],
          ),
        ],
      ),
    );
  }

  // ── ERROR STATE ───────────────────────────────────────────────────────────
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off_rounded,
                size: 56, color: Color(0xFF9BB5A3)),
            const SizedBox(height: 16),
            Text(
              _status,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 14, color: const Color(0xFF9BB5A3)),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                setState(() {
                  _loading = true;
                  _status  = "Memuat lokasi...";
                });
                _initLocation();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B4332),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text("Coba Lagi",
                    style: GoogleFonts.poppins(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── CUSTOM PAINTER JARUM ──────────────────────────────────────────────────────
class _NeedlePainter extends CustomPainter {
  final Color color;
  final bool flip;
  const _NeedlePainter({required this.color, this.flip = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    if (!flip) {
      path.moveTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width / 2, size.height * 0.85);
      path.lineTo(0, size.height);
    } else {
      path.moveTo(size.width / 2, size.height);
      path.lineTo(size.width, 0);
      path.lineTo(size.width / 2, size.height * 0.15);
      path.lineTo(0, 0);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_NeedlePainter old) =>
      old.color != color || old.flip != flip;
}