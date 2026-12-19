import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

class _NeonParticle {
  _NeonParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.maxLife,
    required this.radius,
    required this.color,
    required this.gravityScale,
  });

  double x;
  double y;
  double vx;
  double vy;
  double life;
  final double maxLife;
  final double radius;
  final Color color;
  final double gravityScale;
}

class NeonParticleLayer extends Component {
  final math.Random _random = math.Random();
  final List<_NeonParticle> _particles = [];

  static const int _maxParticles = 160;

  void emitExhaust({
    required Vector2 worldPos,
    required Vector2 bikeVelocity,
    required double bikeAngle,
    required Color color,
  }) {
    final backDirX = -math.cos(bikeAngle);
    final backDirY = -math.sin(bikeAngle);

    for (var i = 0; i < 2; i++) {
      final spread = (_random.nextDouble() - 0.5) * 2.4;
      final speed = 4.5 + _random.nextDouble() * 4.0;
      _addParticle(
        _NeonParticle(
          x: worldPos.x + (_random.nextDouble() - 0.5) * 0.18,
          y: worldPos.y + (_random.nextDouble() - 0.5) * 0.18,
          vx: bikeVelocity.x * 0.25 + backDirX * speed + spread,
          vy: bikeVelocity.y * 0.25 + backDirY * speed + spread,
          life: 0.22 + _random.nextDouble() * 0.18,
          maxLife: 0.40,
          radius: 0.08 + _random.nextDouble() * 0.08,
          color: color,
          gravityScale: 0.15,
        ),
      );
    }
  }

  void emitSparks({
    required Vector2 worldPos,
    required Color color,
    int count = 10,
    double speedScale = 1.0,
  }) {
    for (var i = 0; i < count; i++) {
      final angle = -math.pi * _random.nextDouble();
      final speed = (4.0 + _random.nextDouble() * 9.0) * speedScale;
      _addParticle(
        _NeonParticle(
          x: worldPos.x,
          y: worldPos.y,
          vx: math.cos(angle) * speed - 1.5,
          vy: math.sin(angle) * speed - 1.0,
          life: 0.28 + _random.nextDouble() * 0.25,
          maxLife: 0.53,
          radius: 0.07 + _random.nextDouble() * 0.06,
          color: color,
          gravityScale: 1.0,
        ),
      );
    }
  }

  void emitGemBurst({
    required Vector2 worldPos,
    required Color color,
  }) {
    for (var i = 0; i < 14; i++) {
      final angle = (i / 14) * math.pi * 2 + _random.nextDouble() * 0.2;
      final speed = 4.0 + _random.nextDouble() * 6.0;
      _addParticle(
        _NeonParticle(
          x: worldPos.x,
          y: worldPos.y,
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed,
          life: 0.35 + _random.nextDouble() * 0.15,
          maxLife: 0.50,
          radius: 0.09 + _random.nextDouble() * 0.06,
          color: color,
          gravityScale: 0.2,
        ),
      );
    }
  }

  void _addParticle(_NeonParticle particle) {
    if (_particles.length >= _maxParticles) {
      _particles.removeAt(0);
    }
    _particles.add(particle);
  }

  void clear() {
    _particles.clear();
  }

  @override
  void update(double dt) {
    super.update(dt);
    for (var i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.life -= dt;
      if (p.life <= 0) {
        _particles.removeAt(i);
        continue;
      }
      p.vy += 28.0 * p.gravityScale * dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    for (final p in _particles) {
      final t = (p.life / p.maxLife).clamp(0.0, 1.0);
      final glowPaint = Paint()
        ..color = p.color.withValues(alpha: t * 0.75)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.22);

      final corePaint = Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: t * 0.9)
        ..style = PaintingStyle.fill;

      final pos = Offset(p.x, p.y);
      canvas.drawCircle(pos, p.radius * (0.6 + 0.6 * t), glowPaint);
      canvas.drawCircle(pos, p.radius * 0.45 * t, corePaint);
    }
  }
}
