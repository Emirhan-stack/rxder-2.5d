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
      tagline: 'Classic neon stunt rig',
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
      tagline: 'Blade chassis & turbine rims',
      price: 15,
      primaryColor: Color(0xFF00F3FF),
      primaryCoreColor: Color(0xFFE0FFFF),
      accentColor: Color(0xFF0066FF),
      accentCoreColor: Color(0xFFCDE6FF),
      trailColor: Color(0xFF00F3FF),
      frameStyle: BikeFrameStyle.blade,
      wheelStyle: BikeWheelStyle.turbine,
      helmetStyle: HelmetStyle.visor,
    ),
    BikeSkin(
      id: 'solar_gold',
      name: 'SOLAR FLARE',
      tagline: 'Aero frame & tri-spoke core',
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
      tagline: 'Viper silhouette & hex rims',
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
      tagline: 'Stealth arc & halo helm',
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

/// Shared neon vector renderer used by both the in-game Forge2D bodies
/// and the Garage preview cards so visuals match 1:1.
class BikeArtRenderer {
  static void paintChassis(Canvas canvas, BikeSkin skin) {
    final glowPaint = Paint()
      ..color = skin.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.26
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.32);

    final corePaint = Paint()
      ..color = skin.primaryCoreColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.09
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final accentGlowPaint = Paint()
      ..color = skin.accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.20
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.25);

    final accentCorePaint = Paint()
      ..color = skin.accentCoreColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.07
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final framePath = _buildFramePath(skin.frameStyle);
    canvas.drawPath(framePath, glowPaint);
    canvas.drawPath(framePath, corePaint);

    final detailPath = _buildAccentPath(skin.frameStyle);
    canvas.drawPath(detailPath, accentGlowPaint);
    canvas.drawPath(detailPath, accentCorePaint);

    // Rider torso & arms
    final riderPath = Path()
      ..moveTo(-0.35, -0.30)
      ..lineTo(-0.18, -0.78)
      ..lineTo(0.52, -0.65);

    canvas.drawPath(riderPath, glowPaint);
    canvas.drawPath(riderPath, corePaint);

    _paintHelmet(
      canvas,
      skin.helmetStyle,
      accentGlowPaint,
      accentCorePaint,
      glowPaint,
    );
  }

  static Path _buildFramePath(BikeFrameStyle style) {
    switch (style) {
      case BikeFrameStyle.blade:
        return Path()
          ..moveTo(-1.15, 0.55)
          ..lineTo(-0.45, -0.32)
          ..lineTo(0.85, -0.40)
          ..lineTo(1.15, 0.55)
          ..moveTo(-0.45, -0.32)
          ..lineTo(0.30, 0.22)
          ..lineTo(0.85, -0.40)
          ..moveTo(-1.35, -0.22)
          ..lineTo(-0.45, -0.32);
      case BikeFrameStyle.cyber:
        return Path()
          ..moveTo(-1.15, 0.55)
          ..lineTo(-0.55, -0.15)
          ..lineTo(0.15, -0.38)
          ..lineTo(0.82, -0.28)
          ..lineTo(1.15, 0.55)
          ..moveTo(-0.55, -0.15)
          ..lineTo(0.42, 0.28)
          ..lineTo(0.82, -0.28)
          ..moveTo(-1.28, -0.30)
          ..lineTo(-0.55, -0.15);
      case BikeFrameStyle.viper:
        return Path()
          ..moveTo(-1.15, 0.55)
          ..lineTo(-0.20, -0.20)
          ..lineTo(0.75, -0.45)
          ..lineTo(1.15, 0.55)
          ..moveTo(-0.85, 0.15)
          ..lineTo(0.45, 0.15)
          ..lineTo(0.75, -0.45)
          ..moveTo(-1.32, -0.08)
          ..lineTo(-0.20, -0.20);
      case BikeFrameStyle.phantom:
        return Path()
          ..moveTo(-1.15, 0.55)
          ..quadraticBezierTo(-0.30, -0.48, 0.78, -0.34)
          ..lineTo(1.15, 0.55)
          ..moveTo(-0.62, 0.05)
          ..lineTo(0.35, 0.25)
          ..lineTo(0.78, -0.34)
          ..moveTo(-1.30, -0.18)
          ..lineTo(-0.42, -0.22);
      case BikeFrameStyle.classic:
        return Path()
          ..moveTo(-1.15, 0.55)
          ..lineTo(-0.35, -0.25)
          ..lineTo(0.70, -0.35)
          ..lineTo(1.15, 0.55)
          ..moveTo(-0.35, -0.25)
          ..lineTo(0.25, 0.25)
          ..lineTo(0.70, -0.35)
          ..moveTo(-1.25, -0.15)
          ..lineTo(-0.35, -0.25);
    }
  }

  static Path _buildAccentPath(BikeFrameStyle style) {
    switch (style) {
      case BikeFrameStyle.blade:
        return Path()
          ..moveTo(0.85, -0.40)
          ..lineTo(0.58, -0.72)
          ..moveTo(-1.42, -0.02)
          ..lineTo(-0.85, 0.08)
          ..moveTo(-0.15, 0.05)
          ..lineTo(0.45, -0.15);
      case BikeFrameStyle.cyber:
        return Path()
          ..moveTo(0.82, -0.28)
          ..lineTo(0.55, -0.68)
          ..moveTo(-1.38, 0.04)
          ..lineTo(-0.80, 0.20)
          ..moveTo(-0.20, -0.15)
          ..lineTo(0.45, -0.15);
      case BikeFrameStyle.viper:
        return Path()
          ..moveTo(0.75, -0.45)
          ..lineTo(0.52, -0.72)
          ..moveTo(-1.40, 0.14)
          ..lineTo(-0.90, 0.22)
          ..moveTo(0.05, 0.02)
          ..lineTo(0.62, -0.10);
      case BikeFrameStyle.phantom:
        return Path()
          ..moveTo(0.78, -0.34)
          ..lineTo(0.54, -0.68)
          ..moveTo(-1.36, 0.02)
          ..lineTo(-0.82, 0.12);
      case BikeFrameStyle.classic:
        return Path()
          ..moveTo(0.70, -0.35)
          ..lineTo(0.55, -0.68)
          ..moveTo(-1.35, 0.05)
          ..lineTo(-0.85, 0.15);
    }
  }

  static void _paintHelmet(
    Canvas canvas,
    HelmetStyle style,
    Paint accentGlow,
    Paint accentCore,
    Paint primaryGlow,
  ) {
    const center = Offset(-0.15, -1.05);
    canvas.drawCircle(center, 0.28, accentGlow);
    canvas.drawCircle(center, 0.28, accentCore);

    switch (style) {
      case HelmetStyle.round:
        break;
      case HelmetStyle.visor:
        final visor = Path()
          ..moveTo(-0.02, -1.12)
          ..lineTo(0.16, -1.05)
          ..lineTo(-0.02, -0.96);
        canvas.drawPath(visor, primaryGlow);
        break;
      case HelmetStyle.aero:
        final fin = Path()
          ..moveTo(-0.22, -1.30)
          ..lineTo(-0.56, -1.24)
          ..lineTo(-0.34, -1.05);
        canvas.drawPath(fin, accentGlow);
        canvas.drawPath(fin, accentCore);
        break;
      case HelmetStyle.horned:
        final horn = Path()
          ..moveTo(-0.20, -1.30)
          ..lineTo(-0.38, -1.52)
          ..moveTo(-0.06, -1.31)
          ..lineTo(-0.18, -1.50);
        canvas.drawPath(horn, accentGlow);
        canvas.drawPath(horn, accentCore);
        break;
      case HelmetStyle.halo:
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(-0.15, -1.42),
            width: 0.44,
            height: 0.12,
          ),
          primaryGlow,
        );
        break;
    }
  }

  static void paintWheel(Canvas canvas, BikeSkin skin, double radius) {
    final outerGlow = Paint()
      ..color = skin.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.24
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.30);

    final outerCore = Paint()
      ..color = skin.primaryCoreColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.08;

    final rimPaint = Paint()
      ..color = skin.accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.075
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(Offset.zero, radius - 0.04, outerGlow);
    canvas.drawCircle(Offset.zero, radius - 0.04, outerCore);

    switch (skin.wheelStyle) {
      case BikeWheelStyle.cross:
        canvas.drawCircle(Offset.zero, radius * 0.45, rimPaint);
        canvas.drawLine(
          const Offset(-0.24, 0),
          const Offset(0.24, 0),
          rimPaint,
        );
        canvas.drawLine(
          const Offset(0, -0.24),
          const Offset(0, 0.24),
          rimPaint,
        );
        break;
      case BikeWheelStyle.turbine:
        canvas.drawCircle(Offset.zero, radius * 0.35, rimPaint);
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          canvas.drawLine(
            Offset(math.cos(a) * 0.12, math.sin(a) * 0.12),
            Offset(math.cos(a + 0.45) * 0.36, math.sin(a + 0.45) * 0.36),
            rimPaint,
          );
        }
        break;
      case BikeWheelStyle.triSpoke:
        canvas.drawCircle(Offset.zero, radius * 0.30, rimPaint);
        for (var i = 0; i < 3; i++) {
          final a = i * (2 * math.pi / 3);
          canvas.drawLine(
            Offset.zero,
            Offset(math.cos(a) * (radius - 0.10), math.sin(a) * (radius - 0.10)),
            rimPaint,
          );
        }
        break;
      case BikeWheelStyle.hex:
        final hexPath = Path();
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          final p = Offset(math.cos(a) * radius * 0.52, math.sin(a) * radius * 0.52);
          if (i == 0) {
            hexPath.moveTo(p.dx, p.dy);
          } else {
            hexPath.lineTo(p.dx, p.dy);
          }
        }
        hexPath.close();
        canvas.drawPath(hexPath, rimPaint);
        break;
      case BikeWheelStyle.orb:
        canvas.drawCircle(Offset.zero, radius * 0.52, rimPaint);
        canvas.drawCircle(Offset.zero, radius * 0.16, rimPaint);
        break;
    }
  }
}
