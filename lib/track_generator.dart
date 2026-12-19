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

    // Başlangıç pisti: düz başlangıç + yumuşak tepe + ilk sıçrama rampası tek parça
    final initialPoints = <Vector2>[
      Vector2(-12.0, 0.0),
      Vector2(0.0, 0.0),
      Vector2(24.0, 0.0),
    ];
    _cursorX = 24.0;
    _cursorY = 0.0;

    _appendSmoothHill(initialPoints);
    final takeoff = _appendTakeoffRamp(initialPoints);
    _spawnSegment(initialPoints);

    final gapWidth = 6.5;
    _spawnGem(Vector2(takeoff.x + gapWidth * 0.5, takeoff.y - 2.2));
    _cursorX += gapWidth;
    _cursorY = takeoff.y + 1.8;

    while (_cursorX < 140.0) {
      _generateNextChunk();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!game.bike.isReady) return;

    final bikeX = game.bike.chassisPosition.x;

    while (_cursorX < bikeX + 115.0) {
      _generateNextChunk();
    }

    while (_segments.isNotEmpty && _segments.first.endX < bikeX - 45.0) {
      final oldSegment = _segments.removeAt(0);
      oldSegment.removeFromParent();
    }
  }

  /// Her parçada ek yerlerinde takılma (ghost collision) olmaması için
  /// inişten bir sonraki sıçrama boşluğuna kadar tüm pisti tek ChainShape olarak üretir.
  void _generateNextChunk() {
    final points = <Vector2>[];
    _appendLandingSlope(points, _cursorY);

    final featureCount = 1 + _random.nextInt(2);
    for (var i = 0; i < featureCount; i++) {
      final pattern = _random.nextInt(3);
      if (pattern == 0) {
        _appendFlatSection(points);
      } else if (pattern == 1) {
        _appendSmoothHill(points);
      } else {
        _appendDoubleRoller(points);
      }
    }

    final takeoff = _appendTakeoffRamp(points);
    _spawnSegment(points);

    final gapWidth = 6.5 + _random.nextDouble() * 3.5;
    _spawnGem(Vector2(takeoff.x + gapWidth * 0.5, takeoff.y - 2.2));
    _cursorX += gapWidth;
    _cursorY = takeoff.y + 1.8;
  }

  void _appendFlatSection(List<Vector2> points) {
    final length = 12.0 + _random.nextDouble() * 8.0;
    final startX = _cursorX;
    points.add(Vector2(startX + length * 0.5, _cursorY));
    points.add(Vector2(startX + length, _cursorY));
    _cursorX += length;

    if (_random.nextDouble() < 0.65) {
      _spawnGem(Vector2(startX + length * 0.5, _cursorY - 1.5));
    }
  }

  void _appendSmoothHill(List<Vector2> points) {
    final length = 22.0 + _random.nextDouble() * 10.0;
    final height = 2.4 + _random.nextDouble() * 2.2;
    const steps = 16;
    final startX = _cursorX;

    for (var i = 1; i <= steps; i++) {
      final t = i / steps;
      final x = startX + t * length;
      final y = _cursorY - math.sin(t * math.pi) * height;
      points.add(Vector2(x, y));
    }

    _cursorX += length;
    _spawnGem(Vector2(startX + length * 0.5, _cursorY - height - 1.6));
  }

  void _appendDoubleRoller(List<Vector2> points) {
    final length = 26.0 + _random.nextDouble() * 8.0;
    final amp = 1.6 + _random.nextDouble() * 1.1;
    const steps = 20;
    final startX = _cursorX;

    for (var i = 1; i <= steps; i++) {
      final t = i / steps;
      final x = startX + t * length;
      final y = _cursorY - math.sin(t * 2 * math.pi).abs() * amp;
      points.add(Vector2(x, y));
    }

    _cursorX += length;
    _spawnGem(Vector2(startX + length * 0.25, _cursorY - amp - 1.5));
    _spawnGem(Vector2(startX + length * 0.75, _cursorY - amp - 1.5));
  }

  Vector2 _appendTakeoffRamp(List<Vector2> points) {
    final rampLength = 13.0 + _random.nextDouble() * 4.0;
    final rampHeight = 2.8 + _random.nextDouble() * 1.4;
    const rampSteps = 12;
    final startX = _cursorX;

    for (var i = 1; i <= rampSteps; i++) {
      final t = i / rampSteps;
      final x = startX + t * rampLength;
      final y = _cursorY - (t * t) * rampHeight;
      points.add(Vector2(x, y));
    }

    _cursorX += rampLength;
    _cursorY -= rampHeight;
    return Vector2(_cursorX, _cursorY);
  }

  void _appendLandingSlope(List<Vector2> points, double startY) {
    final landingLength = 16.0 + _random.nextDouble() * 5.0;
    const landingDrop = 2.6;
    const landingSteps = 12;

    for (var i = 0; i <= landingSteps; i++) {
      final t = i / landingSteps;
      final x = _cursorX + t * landingLength;
      final ease = (1 - math.cos(t * math.pi)) * 0.5;
      final y = startY + ease * landingDrop;
      points.add(Vector2(x, y));
    }

    _cursorX += landingLength;
    _cursorY = startY + landingDrop;
  }

  void _spawnSegment(List<Vector2> points) {
    final segment = TrackSegment(points: points);
    _segments.add(segment);
    game.world.add(segment);
  }

  void _spawnGem(Vector2 pos) {
    game.world.add(NeonGem(worldPos: pos));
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
      restitution: 0.02,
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
