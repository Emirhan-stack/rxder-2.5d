import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import 'rider_game.dart';

class NeonGem extends Component with HasGameReference<RiderGame> {
  NeonGem({required this.worldPos});

  final Vector2 worldPos;

  double _phase = 0.0;
  bool _collected = false;

  static const double _pickupRadiusSq = 3.2;

  @override
  void update(double dt) {
    super.update(dt);
    if (_collected || game.isGameOver || !game.bike.isReady) return;

    _phase += dt * 4.5;

    final bikePos = game.bike.chassisPosition;
    final dx = bikePos.x - worldPos.x;
    final dy = bikePos.y - worldPos.y;
    if (dx * dx + dy * dy <= _pickupRadiusSq) {
      _collected = true;
      game.onGemCollected(worldPos);
      removeFromParent();
      return;
    }

    if (worldPos.x < bikePos.x - 45.0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (_collected) return;
    super.render(canvas);

    final bobY = math.sin(_phase) * 0.16;
    final scaleX = 0.65 + 0.35 * math.cos(_phase * 0.8).abs();
    final cx = worldPos.x;
    final cy = worldPos.y + bobY;

    final path = Path()
      ..moveTo(cx, cy - 0.52)
      ..lineTo(cx + 0.42 * scaleX, cy)
      ..lineTo(cx, cy + 0.52)
      ..lineTo(cx - 0.42 * scaleX, cy)
      ..close();

    final glowPaint = Paint()
      ..color = RiderGame.neonBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.22
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.28);

    final fillPaint = Paint()
      ..color = RiderGame.neonBlue.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;

    final corePaint = Paint()
      ..color = const Color(0xFFE0FFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.08
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, corePaint);
  }
}
