import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';

import 'rider_game.dart';
import 'skins.dart';
import 'track_generator.dart';

class BikeComponent extends Component with HasGameReference<RiderGame> {
  BikeComponent({
    required this.startPosition,
    required this.skin,
  });

  final Vector2 startPosition;
  BikeSkin skin;

  late BikeChassis _chassis;
  late BikeWheel _rearWheel;
  late BikeWheel _frontWheel;
  late WheelJoint _rearJoint;
  late WheelJoint _frontJoint;

  bool _isReady = false;
  bool _isAccelerating = false;
  bool _wasGrounded = true;
  double _previousAngle = 0.0;
  double _airRotation = 0.0;
  double _airTime = 0.0;
  int _airFlips = 0;
  double _exhaustTimer = 0.0;

  static const double _driveMotorSpeed = 48.0;
  static const double _maxMotorTorque = 32.0;
  static const double _backflipAngularVelocity = -5.2;

  bool get isReady => _isReady && _chassis.isMounted;
  bool get isGrounded => _rearWheel.isGrounded || _frontWheel.isGrounded;

  Vector2 get chassisPosition =>
      isReady ? _chassis.body.position : startPosition;
  Vector2 get chassisVelocity =>
      isReady ? _chassis.body.linearVelocity : Vector2.zero();

  void updateSkin(BikeSkin newSkin) {
    skin = newSkin;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _chassis = BikeChassis(initialPosition: startPosition, parentBike: this);
    _rearWheel = BikeWheel(
      initialPosition: startPosition + Vector2(-1.20, 0.72),
      isRear: true,
      parentBike: this,
    );
    _frontWheel = BikeWheel(
      initialPosition: startPosition + Vector2(1.20, 0.72),
      isRear: false,
      parentBike: this,
    );

    await game.world.addAll([_chassis, _rearWheel, _frontWheel]);

    final rearJointDef = WheelJointDef()
      ..initialize(
        _chassis.body,
        _rearWheel.body,
        _rearWheel.body.worldCenter,
        Vector2(0, 1),
      )
      ..enableMotor = true
      ..motorSpeed = _driveMotorSpeed
      ..maxMotorTorque = 0.0
      ..frequencyHz = 11.5
      ..dampingRatio = 0.85;

    final frontJointDef = WheelJointDef()
      ..initialize(
        _chassis.body,
        _frontWheel.body,
        _frontWheel.body.worldCenter,
        Vector2(0, 1),
      )
      ..enableMotor = false
      ..motorSpeed = 0.0
      ..maxMotorTorque = 0.0
      ..frequencyHz = 11.5
      ..dampingRatio = 0.85;

    _rearJoint = WheelJoint(rearJointDef);
    _frontJoint = WheelJoint(frontJointDef);

    game.world.createJoint(_rearJoint);
    game.world.createJoint(_frontJoint);

    _previousAngle = _chassis.body.angle;
    _isReady = true;
  }

  void setAccelerating(bool value) {
    _isAccelerating = value;
    if (!isReady) return;

    if (!value) {
      _rearJoint.setMaxMotorTorque(0.0);
      if (!isGrounded) {
        _chassis.body.angularVelocity = 0.0;
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isReady || !game.hasStarted || game.isGameOver) return;

    final grounded = isGrounded;

    // 1. Motor torku (yerde) veya backflip açısal hızı (havada)
    if (_isAccelerating) {
      if (grounded) {
        _rearJoint.setMaxMotorTorque(_maxMotorTorque);
        // Tek tekerde aşırı arkaya devrilmeyi yumuşakça dizginle
        if (_chassis.body.angularVelocity < -1.8) {
          _chassis.body.angularVelocity = -1.8;
        }
      } else {
        _rearJoint.setMaxMotorTorque(0.0);
        // Küçük tümsek sıçramalarında hemen taklaya geçmemek için kısa gecikme
        if (_airTime > 0.10) {
          final lerpT = (dt * 14.0).clamp(0.0, 1.0);
          _chassis.body.angularVelocity = lerpDouble(
                _chassis.body.angularVelocity,
                _backflipAngularVelocity,
                lerpT,
              ) ??
              _backflipAngularVelocity;
        }
      }

      // Egzoz parçacık izi
      _exhaustTimer += dt;
      if (_exhaustTimer >= 0.025) {
        _exhaustTimer = 0.0;
        final exhaustWorld = _chassis.body.worldPoint(Vector2(-1.38, 0.10));
        game.particleLayer.emitExhaust(
          worldPos: exhaustWorld,
          bikeVelocity: _chassis.body.linearVelocity,
          bikeAngle: _chassis.body.angle,
          color: skin.trailColor,
        );
      }
    } else {
      _rearJoint.setMaxMotorTorque(0.0);
    }

    // 2. Havada geçen süre, flip algılama ve kusursuz iniş kontrolü
    final currentAngle = _chassis.body.angle;
    final deltaAngle = currentAngle - _previousAngle;
    _previousAngle = currentAngle;

    if (!grounded) {
      _airTime += dt;
      _airRotation += deltaAngle;
      if (_airRotation.abs() >= 2 * math.pi) {
        _airRotation -= _airRotation.sign * 2 * math.pi;
        _airFlips += 1;
        game.onFlipCompleted(_airFlips);
      }
    } else {
      if (!_wasGrounded && _airTime > 0.35) {
        final normalized = _normalizeAngle(currentAngle);
        if (normalized.abs() <= 0.42) {
          game.onPerfectLanding();
          _chassis.body.applyLinearImpulse(Vector2(6.5, 0));
        }
      }
      _airTime = 0.0;
      _airRotation = 0.0;
      _airFlips = 0;
    }

    _wasGrounded = grounded;

    // 3. Uçuruma düşme kontrolü
    if (_chassis.body.position.y > game.trackGenerator.lowestTrackY + 25.0) {
      game.triggerGameOver();
    }
  }

  double _normalizeAngle(double angle) {
    var a = angle % (2 * math.pi);
    if (a > math.pi) a -= 2 * math.pi;
    if (a < -math.pi) a += 2 * math.pi;
    return a;
  }

  @override
  void onRemove() {
    _isReady = false;
    if (_chassis.isMounted) _chassis.removeFromParent();
    if (_rearWheel.isMounted) _rearWheel.removeFromParent();
    if (_frontWheel.isMounted) _frontWheel.removeFromParent();
    super.onRemove();
  }
}

class BikeChassis extends BodyComponent<RiderGame> with ContactCallbacks {
  BikeChassis({
    required this.initialPosition,
    required this.parentBike,
  });

  final Vector2 initialPosition;
  final BikeComponent parentBike;

  static const String helmetFixtureTag = 'rider_helmet';

  @override
  Body createBody() {
    renderBody = false;

    final bodyDef = BodyDef(
      type: BodyType.dynamic,
      position: initialPosition,
      angularDamping: 0.55,
      userData: this,
    );

    final body = world.createBody(bodyDef);

    final chassisShape = PolygonShape()
      ..set([
        Vector2(-1.20, 0.02),
        Vector2(1.20, 0.02),
        Vector2(0.85, -0.45),
        Vector2(-0.85, -0.45),
      ]);

    body.createFixture(
      FixtureDef(
        chassisShape,
        density: 2.0,
        friction: 0.2,
        restitution: 0.05,
        filter: Filter()..groupIndex = -1,
      ),
    );

    final helmetShape = CircleShape()
      ..radius = 0.34
      ..position.setValues(-0.15, -1.05);

    body.createFixture(
      FixtureDef(
        helmetShape,
        density: 0.15,
        friction: 0.2,
        restitution: 0.05,
        userData: helmetFixtureTag,
        filter: Filter()..groupIndex = -1,
      ),
    );

    return body;
  }

  @override
  void beginContact(Object other, Contact contact) {
    super.beginContact(other, contact);
    if (other is TrackSegment && game.hasStarted && !game.isGameOver) {
      final hitHelmet = contact.fixtureA.userData == helmetFixtureTag ||
          contact.fixtureB.userData == helmetFixtureTag;
      if (hitHelmet) {
        final impactPos = body.worldPoint(Vector2(-0.15, -1.05));
        game.particleLayer.emitSparks(
          worldPos: impactPos,
          color: parentBike.skin.accentColor,
          count: 22,
          speedScale: 1.4,
        );
        game.triggerScreenShake(0.45);
        game.triggerGameOver();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    BikeArtRenderer.paintChassis(canvas, parentBike.skin);
  }
}

class BikeWheel extends BodyComponent<RiderGame> with ContactCallbacks {
  BikeWheel({
    required this.initialPosition,
    required this.isRear,
    required this.parentBike,
  });

  final Vector2 initialPosition;
  final bool isRear;
  final BikeComponent parentBike;

  static const double wheelRadius = 0.52;

  int _groundContacts = 0;
  bool get isGrounded => _groundContacts > 0;

  @override
  Body createBody() {
    renderBody = false;

    final bodyDef = BodyDef(
      type: BodyType.dynamic,
      position: initialPosition,
      angularDamping: 0.2,
      userData: this,
    );

    final shape = CircleShape()..radius = wheelRadius;

    final fixtureDef = FixtureDef(
      shape,
      density: isRear ? 1.4 : 1.0,
      friction: 1.85,
      restitution: 0.05,
      filter: Filter()..groupIndex = -1,
    );

    return world.createBody(bodyDef)..createFixture(fixtureDef);
  }

  @override
  void beginContact(Object other, Contact contact) {
    super.beginContact(other, contact);
    if (other is TrackSegment) {
      final wasAirborne = _groundContacts == 0;
      _groundContacts++;

      if (wasAirborne && game.hasStarted && !game.isGameOver) {
        final speed = body.linearVelocity.length;
        if (speed > 8.0) {
          game.particleLayer.emitSparks(
            worldPos: body.worldCenter + Vector2(0, wheelRadius * 0.8),
            color: parentBike.skin.accentColor,
            count: 8,
            speedScale: (speed / 20.0).clamp(0.6, 1.4),
          );
        }
      }
    }
  }

  @override
  void endContact(Object other, Contact contact) {
    super.endContact(other, contact);
    if (other is TrackSegment) {
      _groundContacts = math.max(0, _groundContacts - 1);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    BikeArtRenderer.paintWheel(canvas, parentBike.skin, wheelRadius);
  }
}
