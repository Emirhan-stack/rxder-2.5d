import 'dart:math' as math;
import 'dart:ui';

enum BikeFrameStyle {
  classic,
  blade,
  cyber,
  viper,
  phantom,
}

enum BikeWheelStyle {
  cross,
  turbine,
  triSpoke,
  hex,
  orb,
}

enum HelmetStyle {
  round,
  visor,
  aero,
  horned,
  halo,
}

class BikeSkin {
  const BikeSkin({
    required this.id,
    required this.name,
    required this.tagline,
    required this.price,
    required this.primaryColor,
    required this.primaryCoreColor,
    required this.accentColor,
    required this.accentCoreColor,
    required this.trailColor,
    required this.frameStyle,
    required this.wheelStyle,
    required this.helmetStyle,
  });

  final String id;
  final String name;
  final String tagline;
  final int price;
  final Color primaryColor;
  final Color primaryCoreColor;
  final Color accentColor;
  final Color accentCoreColor;
  final Color trailColor;
  final BikeFrameStyle frameStyle;
  final BikeWheelStyle wheelStyle;
  final HelmetStyle helmetStyle;

  static const List<BikeSkin> catalog = [
    BikeSkin(
      id: 'cyber_pink',
      name: 'CYBER PINK',
      tagline: 'Neon superbike & aero suit',
      price: 0,
      primaryColor: Color(0xFFFF007F),
      primaryCoreColor: Color(0xFFFFD6EC),
      accentColor: Color(0xFFFF6B00),
      accentCoreColor: Color(0xFFFFE4C4),
      trailColor: Color(0xFFFF2A95),
      frameStyle: BikeFrameStyle.classic,
      wheelStyle: BikeWheelStyle.cross,
      helmetStyle: HelmetStyle.round,
    ),
    BikeSkin(
      id: 'electric_cyan',
      name: 'HYPER CYAN',
      tagline: 'Blade fairing & turbine rims',
      price: 15,
      primaryColor: Color(0xFF00F3FF),
      primaryCoreColor: Color(0xFFE0FFFF),
      accentColor: Color(0xFF2979FF),
      accentCoreColor: Color(0xFFD6E8FF),
      trailColor: Color(0xFF00F3FF),
      frameStyle: BikeFrameStyle.blade,
      wheelStyle: BikeWheelStyle.turbine,
      helmetStyle: HelmetStyle.visor,
    ),
    BikeSkin(
      id: 'solar_gold',
      name: 'SOLAR FLARE',
      tagline: 'Track cowl & tri-spoke rims',
      price: 30,
      primaryColor: Color(0xFFFFCC00),
      primaryCoreColor: Color(0xFFFFF8D6),
      accentColor: Color(0xFFFF3B00),
      accentCoreColor: Color(0xFFFFD9CC),
      trailColor: Color(0xFFFF9900),
      frameStyle: BikeFrameStyle.cyber,
      wheelStyle: BikeWheelStyle.triSpoke,
      helmetStyle: HelmetStyle.aero,
    ),
    BikeSkin(
      id: 'toxic_venom',
      name: 'TOXIC VENOM',
      tagline: 'Viper nose & hex alloy rims',
      price: 50,
      primaryColor: Color(0xFF39FF14),
      primaryCoreColor: Color(0xFFE4FFDE),
      accentColor: Color(0xFF00F3FF),
      accentCoreColor: Color(0xFFD9FFFF),
      trailColor: Color(0xFF39FF14),
      frameStyle: BikeFrameStyle.viper,
      wheelStyle: BikeWheelStyle.hex,
      helmetStyle: HelmetStyle.horned,
    ),
    BikeSkin(
      id: 'phantom_violet',
      name: 'PHANTOM X',
      tagline: 'Stealth GP body & orb core',
      price: 80,
      primaryColor: Color(0xFFB829FF),
      primaryCoreColor: Color(0xFFF3DBFF),
      accentColor: Color(0xFFFF007F),
      accentCoreColor: Color(0xFFFFD6EC),
      trailColor: Color(0xFFC850FF),
      frameStyle: BikeFrameStyle.phantom,
      wheelStyle: BikeWheelStyle.orb,
      helmetStyle: HelmetStyle.halo,
    ),
  ];

  static BikeSkin byId(String id) {
    for (final skin in catalog) {
      if (skin.id == id) return skin;
    }
    return catalog.first;
  }
}

/// Shared neon superbike vector renderer used by both in-game Forge2D bodies
/// and Garage preview cards so visuals match 1:1.
class BikeArtRenderer {
  static const Color _bodyFill = Color(0xFF0A0C16);
  static const Color _suitFill = Color(0xFF0F1220);

  static void paintChassis(Canvas canvas, BikeSkin skin) {
    final fillBody = Paint()
      ..color = _bodyFill
      ..style = PaintingStyle.fill;

    final fillSuit = Paint()
      ..color = _suitFill
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = skin.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.16
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.22);

    final corePaint = Paint()
      ..color = skin.primaryCoreColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.055
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final accentGlowPaint = Paint()
      ..color = skin.accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.13
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.18);

    final accentCorePaint = Paint()
      ..color = skin.accentCoreColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.048
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // 1. Arka salıncak (swingarm) & egzoz
    final swingarm = Path()
      ..moveTo(-1.20, 0.72)
      ..lineTo(-0.42, 0.24)
      ..lineTo(-0.32, 0.42)
      ..lineTo(-1.14, 0.76)
      ..close();
    canvas.drawPath(swingarm, fillBody);
    canvas.drawPath(swingarm, glowPaint);
    canvas.drawPath(swingarm, corePaint);

    final exhaust = Path()
      ..moveTo(-0.62, 0.34)
      ..lineTo(-1.38, -0.02)
      ..lineTo(-1.32, -0.14)
      ..lineTo(-0.52, 0.20)
      ..close();
    canvas.drawPath(exhaust, fillBody);
    canvas.drawPath(exhaust, accentGlowPaint);
    canvas.drawPath(exhaust, accentCorePaint);

    // 2. Ön süspansiyon çatalı (inverted fork) & çamurluk
    final fork = Path()
      ..moveTo(0.66, -0.34)
      ..lineTo(1.20, 0.72)
      ..moveTo(0.76, -0.30)
      ..lineTo(1.25, 0.66);
    canvas.drawPath(fork, accentGlowPaint);
    canvas.drawPath(fork, accentCorePaint);

    final fender = Path()
      ..moveTo(0.76, 0.26)
      ..quadraticBezierTo(1.16, 0.06, 1.48, 0.24);
    canvas.drawPath(fender, glowPaint);
    canvas.drawPath(fender, corePaint);

    // 3. Ana sportbike gövdesi (kuyruk, depo, ön grenaj, alt sakal)
    final bodyHull = _buildBodyHull(skin.frameStyle);
    canvas.drawPath(bodyHull, fillBody);
    canvas.drawPath(bodyHull, glowPaint);
    canvas.drawPath(bodyHull, corePaint);

    // Ön cam (windscreen) ve far vurgusu
    final cowlAccent = _buildCowlAccent(skin.frameStyle);
    canvas.drawPath(cowlAccent, accentGlowPaint);
    canvas.drawPath(cowlAccent, accentCorePaint);

    // Motor bloğu / yan hava kanalı vurgusu
    canvas.drawCircle(const Offset(-0.08, 0.16), 0.18, accentGlowPaint);
    canvas.drawCircle(const Offset(-0.08, 0.16), 0.18, accentCorePaint);

    // 4. Aerodinamik yarışçı silüeti (bacak, diz, bot, eğilmiş gövde, kol)
    final riderLeg = Path()
      ..moveTo(-0.55, -0.18)
      ..lineTo(-0.18, -0.10)
      ..lineTo(0.06, 0.08)
      ..lineTo(-0.18, 0.44)
      ..lineTo(-0.34, 0.44)
      ..lineTo(-0.14, 0.12)
      ..lineTo(-0.52, -0.02)
      ..close();
    canvas.drawPath(riderLeg, fillSuit);
    canvas.drawPath(riderLeg, glowPaint);
    canvas.drawPath(riderLeg, corePaint);

    final riderTorso = Path()
      ..moveTo(-0.56, -0.18)
      ..quadraticBezierTo(-0.46, -0.68, -0.04, -0.82)
      ..lineTo(0.22, -0.74)
      ..lineTo(0.56, -0.46)
      ..lineTo(0.46, -0.40)
      ..lineTo(0.14, -0.60)
      ..lineTo(-0.18, -0.46)
      ..lineTo(-0.36, -0.16)
      ..close();
    canvas.drawPath(riderTorso, fillSuit);
    canvas.drawPath(riderTorso, glowPaint);
    canvas.drawPath(riderTorso, corePaint);

    // Yarış tulumu sırt & kol neon şeridi
    final suitStripe = Path()
      ..moveTo(-0.44, -0.34)
      ..quadraticBezierTo(-0.30, -0.68, -0.02, -0.76)
      ..moveTo(0.18, -0.68)
      ..lineTo(0.32, -0.52)
      ..lineTo(0.54, -0.44);
    canvas.drawPath(suitStripe, accentGlowPaint);
    canvas.drawPath(suitStripe, accentCorePaint);

    // 5. Full-face aerodinamik kask ve vizör
    _paintHelmet(
      canvas,
      skin.helmetStyle,
      fillSuit,
      glowPaint,
      corePaint,
      accentGlowPaint,
      accentCorePaint,
    );
  }

  static Path _buildBodyHull(BikeFrameStyle style) {
    switch (style) {
      case BikeFrameStyle.blade:
        return Path()
          ..moveTo(-1.38, -0.34)
          ..lineTo(-0.62, -0.22)
          ..lineTo(-0.22, -0.38)
          ..lineTo(0.28, -0.46)
          ..lineTo(0.76, -0.34)
          ..lineTo(1.26, -0.38)
          ..lineTo(0.92, 0.08)
          ..lineTo(0.48, 0.36)
          ..lineTo(-0.38, 0.34)
          ..lineTo(-0.60, 0.02)
          ..lineTo(-1.05, -0.10)
          ..close();
      case BikeFrameStyle.cyber:
        return Path()
          ..moveTo(-1.34, -0.28)
          ..lineTo(-0.60, -0.20)
          ..lineTo(-0.18, -0.42)
          ..lineTo(0.32, -0.44)
          ..lineTo(0.74, -0.32)
          ..lineTo(1.16, -0.34)
          ..lineTo(1.06, 0.02)
          ..lineTo(0.46, 0.38)
          ..lineTo(-0.42, 0.36)
          ..lineTo(-0.68, 0.02)
          ..lineTo(-1.12, -0.10)
          ..close();
      case BikeFrameStyle.viper:
        return Path()
          ..moveTo(-1.36, -0.36)
          ..lineTo(-0.64, -0.18)
          ..lineTo(-0.16, -0.40)
          ..lineTo(0.36, -0.48)
          ..lineTo(0.84, -0.30)
          ..lineTo(1.28, -0.24)
          ..lineTo(0.94, 0.14)
          ..lineTo(0.42, 0.36)
          ..lineTo(-0.36, 0.32)
          ..lineTo(-0.62, 0.04)
          ..lineTo(-1.08, -0.12)
          ..close();
      case BikeFrameStyle.phantom:
        return Path()
          ..moveTo(-1.34, -0.30)
          ..quadraticBezierTo(-0.76, -0.22, -0.24, -0.38)
          ..quadraticBezierTo(0.22, -0.54, 0.72, -0.34)
          ..quadraticBezierTo(1.08, -0.34, 1.22, -0.18)
          ..quadraticBezierTo(0.92, 0.16, 0.44, 0.36)
          ..lineTo(-0.38, 0.34)
          ..lineTo(-0.62, 0.02)
          ..close();
      case BikeFrameStyle.classic:
        return Path()
          ..moveTo(-1.34, -0.30)
          ..lineTo(-0.62, -0.20)
          ..quadraticBezierTo(-0.18, -0.42, 0.30, -0.45)
          ..lineTo(0.72, -0.34)
          ..lineTo(1.18, -0.28)
          ..lineTo(0.92, 0.10)
          ..lineTo(0.44, 0.36)
          ..lineTo(-0.38, 0.34)
          ..lineTo(-0.62, 0.04)
          ..lineTo(-1.06, -0.12)
          ..close();
    }
  }

  static Path _buildCowlAccent(BikeFrameStyle style) {
    final base = Path()
      // Ön cam (windscreen)
      ..moveTo(0.62, -0.36)
      ..quadraticBezierTo(0.74, -0.60, 0.96, -0.46)
      // Ön LED far şeridi
      ..moveTo(0.94, -0.24)
      ..lineTo(1.18, -0.22)
      // Yan grenaj hava kanalı
      ..moveTo(0.18, -0.18)
      ..lineTo(0.64, -0.06)
      ..lineTo(0.44, 0.14);

    if (style == BikeFrameStyle.blade || style == BikeFrameStyle.viper) {
      base
        ..moveTo(0.84, -0.12)
        ..lineTo(1.16, -0.04);
    }
    return base;
  }

  static void _paintHelmet(
    Canvas canvas,
    HelmetStyle style,
    Paint fillSuit,
    Paint primaryGlow,
    Paint primaryCore,
    Paint accentGlow,
    Paint accentCore,
  ) {
    final shell = Path()
      ..moveTo(-0.30, -0.96)
      ..quadraticBezierTo(-0.34, -1.26, -0.04, -1.28)
      ..quadraticBezierTo(0.20, -1.26, 0.22, -1.04)
      ..lineTo(0.16, -0.88)
      ..quadraticBezierTo(-0.08, -0.84, -0.30, -0.96)
      ..close();

    canvas.drawPath(shell, fillSuit);
    canvas.drawPath(shell, primaryGlow);
    canvas.drawPath(shell, primaryCore);

    // Parlayan kask vizörü
    final visor = Path()
      ..moveTo(-0.02, -1.12)
      ..lineTo(0.20, -1.08)
      ..lineTo(0.16, -0.96)
      ..lineTo(-0.04, -1.00)
      ..close();
    canvas.drawPath(visor, accentGlow);
    canvas.drawPath(visor, accentCore);

    switch (style) {
      case HelmetStyle.round:
        break;
      case HelmetStyle.visor:
        final brow = Path()
          ..moveTo(-0.22, -1.18)
          ..lineTo(0.14, -1.16);
        canvas.drawPath(brow, accentGlow);
        canvas.drawPath(brow, accentCore);
        break;
      case HelmetStyle.aero:
        final spoiler = Path()
          ..moveTo(-0.24, -1.22)
          ..lineTo(-0.56, -1.24)
          ..lineTo(-0.32, -1.06);
        canvas.drawPath(spoiler, accentGlow);
        canvas.drawPath(spoiler, accentCore);
        break;
      case HelmetStyle.horned:
        final horn = Path()
          ..moveTo(-0.14, -1.25)
          ..lineTo(-0.34, -1.48)
          ..moveTo(0.02, -1.25)
          ..lineTo(-0.12, -1.45);
        canvas.drawPath(horn, accentGlow);
        canvas.drawPath(horn, accentCore);
        break;
      case HelmetStyle.halo:
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(-0.06, -1.40),
            width: 0.44,
            height: 0.11,
          ),
          primaryGlow,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(-0.06, -1.40),
            width: 0.44,
            height: 0.11,
          ),
          primaryCore,
        );
        break;
    }
  }

  static void paintWheel(Canvas canvas, BikeSkin skin, double radius) {
    // Kalın koyu kauçuk lastik dolgusu (sportbike tekerlek hissi)
    final tirePaint = Paint()
      ..color = const Color(0xFF0A0C15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.20;

    final outerGlow = Paint()
      ..color = skin.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.14
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.22);

    final outerCore = Paint()
      ..color = skin.primaryCoreColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.05;

    final rimPaint = Paint()
      ..color = skin.accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.06
      ..strokeCap = StrokeCap.round;

    final rimCore = Paint()
      ..color = skin.accentCoreColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.025
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(Offset.zero, radius - 0.11, tirePaint);
    canvas.drawCircle(Offset.zero, radius - 0.03, outerGlow);
    canvas.drawCircle(Offset.zero, radius - 0.03, outerCore);

    // İç jant halkası + göbek
    canvas.drawCircle(Offset.zero, radius * 0.56, rimPaint);
    canvas.drawCircle(Offset.zero, radius * 0.56, rimCore);
    canvas.drawCircle(Offset.zero, radius * 0.18, outerCore);

    switch (skin.wheelStyle) {
      case BikeWheelStyle.cross:
        for (var i = 0; i < 5; i++) {
          final a = i * (2 * math.pi / 5);
          final p1 = Offset(math.cos(a) * 0.10, math.sin(a) * 0.10);
          final p2 = Offset(math.cos(a) * 0.29, math.sin(a) * 0.29);
          canvas.drawLine(p1, p2, rimPaint);
          canvas.drawLine(p1, p2, rimCore);
        }
        break;
      case BikeWheelStyle.turbine:
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          final p1 = Offset(math.cos(a) * 0.10, math.sin(a) * 0.10);
          final p2 = Offset(math.cos(a + 0.45) * 0.30, math.sin(a + 0.45) * 0.30);
          canvas.drawLine(p1, p2, rimPaint);
          canvas.drawLine(p1, p2, rimCore);
        }
        break;
      case BikeWheelStyle.triSpoke:
        for (var i = 0; i < 3; i++) {
          final a = i * (2 * math.pi / 3);
          final p1 = Offset(math.cos(a) * 0.10, math.sin(a) * 0.10);
          final p2 = Offset(math.cos(a) * 0.30, math.sin(a) * 0.30);
          canvas.drawLine(p1, p2, rimPaint);
          canvas.drawLine(p1, p2, rimCore);
        }
        break;
      case BikeWheelStyle.hex:
        final hexPath = Path();
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          final p = Offset(math.cos(a) * radius * 0.42, math.sin(a) * radius * 0.42);
          if (i == 0) {
            hexPath.moveTo(p.dx, p.dy);
          } else {
            hexPath.lineTo(p.dx, p.dy);
          }
        }
        hexPath.close();
        canvas.drawPath(hexPath, rimPaint);
        canvas.drawPath(hexPath, rimCore);
        break;
      case BikeWheelStyle.orb:
        canvas.drawCircle(Offset.zero, radius * 0.36, rimPaint);
        canvas.drawCircle(Offset.zero, radius * 0.36, rimCore);
        break;
    }
  }
}
