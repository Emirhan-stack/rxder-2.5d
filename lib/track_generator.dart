import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';

import 'collectibles.dart';
import 'rider_game.dart';

class TrackGenerator extends Component with HasGameReference<RiderGame> {
  final math.Random _random = math.Random();
  final List<TrackSegment> _segments = [];

  double _cursorX = -12.0;
  double _cursorY = 0.0;

  double get lowestTrackY {
    if (_segments.isEmpty) return _cursorY;
    var maxY = _cursorY;
    for (final segment in _segments) {
      if (segment.maxY > maxY) {
        maxY = segment.maxY;
      }
    }
    return maxY;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    await _spawnSegment([
      Vector2(-12.0, 0.0),
      Vector2(0.0, 0.0),
      Vector2(18.0, 0.0),
      Vector2(30.0, 0.0),
    ]);
    _cursorX = 30.0;
    _cursorY = 0.0;

    while (_cursorX < 120.0) {
      await _generateNextPiece();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!game.bike.isReady) return;

    final bikeX = game.bike.chassisPosition.x;

    while (_cursorX < bikeX + 95.0) {
      _generateNextPiece();
    }

    while (_segments.isNotEmpty && _segments.first.endX < bikeX - 45.0) {
      final oldSegment = _segments.removeAt(0);
      oldSegment.removeFromParent();
    }
  }

  Future<void> _generateNextPiece() async {
    final pattern = _random.nextInt(4);
    switch (pattern) {
      case 0:
        await _buildSmoothHill();
        break;
      case 1:
        await _buildJumpRampWithGap();
        break;
      case 2:
        await _buildDoubleRoller();
        break;
      default:
        await _buildFlatBoostSection();
        break;
    }
  }

  Future<void> _buildFlatBoostSection() async {
    final length = 14.0 + _random.nextDouble() * 10.0;
    final startX = _cursorX;
    final points = <Vector2>[
      Vector2(startX, _cursorY),
      Vector2(startX + length * 0.5, _cursorY),
      Vector2(startX + length, _cursorY),
    ];
    _cursorX += length;
    await _spawnSegment(points);

    if (_random.nextDouble() < 0.6) {
      await _spawnGem(Vector2(startX + length * 0.5, _cursorY - 1.5));
    }
  }

  Future<void> _buildSmoothHill() async {
    final length = 22.0 + _random.nextDouble() * 12.0;
    final height = 2.8 + _random.nextDouble() * 3.0;
    const steps = 14;
    final startX = _cursorX;

    final points = <Vector2>[];
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = startX + t * length;
      final y = _cursorY - math.sin(t * math.pi) * height;
      points.add(Vector2(x, y));
    }

    _cursorX += length;
    await _spawnSegment(points);

    await _spawnGem(Vector2(startX + length * 0.5, _cursorY - height - 1.6));
  }

  Future<void> _buildJumpRampWithGap() async {
    final rampLength = 12.0 + _random.nextDouble() * 4.0;
    final rampHeight = 4.2 + _random.nextDouble() * 2.2;
    const rampSteps = 10;

    final rampPoints = <Vector2>[];
    for (var i = 0; i <= rampSteps; i++) {
      final t = i / rampSteps;
      final x = _cursorX + t * rampLength;
      final y = _cursorY - (t * t) * rampHeight;
      rampPoints.add(Vector2(x, y));
    }

    final takeoffX = _cursorX + rampLength;
    final takeoffY = _cursorY - rampHeight;
    _cursorX = takeoffX;
    await _spawnSegment(rampPoints);

    final gapWidth = 9.0 + _random.nextDouble() * 5.0;

    // Havada süzülen ödül elması
    await _spawnGem(
      Vector2(takeoffX + gapWidth * 0.5, takeoffY - 2.6),
    );

    _cursorX += gapWidth;

    final landingStartY = takeoffY + 2.5;
    final landingLength = 16.0 + _random.nextDouble() * 6.0;
    const landingDrop = 3.2;
    const landingSteps = 10;

    final landingPoints = <Vector2>[];
    for (var i = 0; i <= landingSteps; i++) {
      final t = i / landingSteps;
      final x = _cursorX + t * landingLength;
      final ease = (1 - math.cos(t * math.pi)) * 0.5;
      final y = landingStartY + ease * landingDrop;
      landingPoints.add(Vector2(x, y));
    }

    _cursorX += landingLength;
    _cursorY = landingStartY + landingDrop;
    await _spawnSegment(landingPoints);
  }

  Future<void> _buildDoubleRoller() async {
    final length = 28.0 + _random.nextDouble() * 8.0;
    final amp = 2.0 + _random.nextDouble() * 1.4;
    const steps = 18;
    final startX = _cursorX;

    final points = <Vector2>[];
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = startX + t * length;
      final y = _cursorY - math.sin(t * 2 * math.pi).abs() * amp;
      points.add(Vector2(x, y));
    }

    _cursorX += length;
    await _spawnSegment(points);

    await _spawnGem(Vector2(startX + length * 0.25, _cursorY - amp - 1.5));
    await _spawnGem(Vector2(startX + length * 0.75, _cursorY - amp - 1.5));
  }

  Future<void> _spawnSegment(List<Vector2> points) async {
    final segment = TrackSegment(points: points);
    _segments.add(segment);
    await game.world.add(segment);
  }

  Future<void> _spawnGem(Vector2 pos) async {
    await game.world.add(NeonGem(worldPos: pos));
  }

  @override
  void onRemove() {
    for (final segment in _segments) {
      if (segment.isMounted) {
        segment.removeFromParent();
      }
    }
    _segments.clear();
    super.onRemove();
  }
}

class TrackSegment extends BodyComponent<RiderGame> {
  TrackSegment({required this.points});

  final List<Vector2> points;

  double get endX => points.last.x;

  double get maxY {
    var result = points.first.y;
    for (final p in points) {
      if (p.y > result) result = p.y;
    }
    return result;
  }

  late final Path _trackPath;

  @override
  Body createBody() {
    renderBody = false;

    _trackPath = Path()..moveTo(points.first.x, points.first.y);
    for (var i = 1; i < points.length; i++) {
      _trackPath.lineTo(points[i].x, points[i].y);
    }

    final chainShape = ChainShape()..createChain(points);
    final fixtureDef = FixtureDef(
      chainShape,
      friction: 0.95,
      restitution: 0.05,
    );

    final bodyDef = BodyDef(
      type: BodyType.static,
      position: Vector2.zero(),
      userData: this,
    );

    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final outerGlow = Paint()
      ..color = RiderGame.neonBlue.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.55);

    final midGlow = Paint()
      ..color = RiderGame.neonBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.16);

    final coreLine = Paint()
      ..color = const Color(0xFFE0FFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(_trackPath, outerGlow);
    canvas.drawPath(_trackPath, midGlow);
    canvas.drawPath(_trackPath, coreLine);
  }
}
