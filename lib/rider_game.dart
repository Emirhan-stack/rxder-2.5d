import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/parallax.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bike.dart';
import 'particles.dart';
import 'skins.dart';
import 'track_generator.dart';

class RiderGame extends Forge2DGame with TapCallbacks {
  RiderGame() : super(gravity: Vector2(0, 15.0));

  static const String menuOverlayId = 'menu';
  static const String garageOverlayId = 'garage';
  static const String hudOverlayId = 'hud';
  static const String pauseOverlayId = 'pause';
  static const String gameOverOverlayId = 'gameOver';

  static const Color neonBackground = Color(0xFF050508);
  static const Color neonBlue = Color(0xFF00F3FF);
  static const Color neonPink = Color(0xFFFF007F);
  static const Color neonOrange = Color(0xFFFF6B00);

  static const String _prefBestScore = 'best_score';
  static const String _prefTotalGems = 'total_gems';
  static const String _prefUnlockedSkins = 'unlocked_skins';
  static const String _prefSelectedSkin = 'selected_skin';

  late BikeComponent bike;
  late TrackGenerator trackGenerator;
  late NeonParticleLayer particleLayer;

  ParallaxComponent? _parallax;
  SharedPreferences? _prefs;
  final math.Random _shakeRandom = math.Random();

  final ValueNotifier<int> scoreNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> bestScoreNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> flipsNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> totalGemsNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> runGemsNotifier = ValueNotifier<int>(0);
  final ValueNotifier<String?> trickMessageNotifier =
      ValueNotifier<String?>(null);
  final ValueNotifier<String> selectedSkinIdNotifier =
      ValueNotifier<String>(BikeSkin.catalog.first.id);
  final ValueNotifier<Set<String>> unlockedSkinsNotifier =
      ValueNotifier<Set<String>>({BikeSkin.catalog.first.id});

  bool hasStarted = false;
  bool isPaused = false;
  bool isGameOver = false;
  bool isHolding = false;

  int _flipBonus = 0;
  int _distanceScore = 0;
  double _trickTimer = 0.0;
  double _shakeTimer = 0.0;
  double _shakeIntensity = 0.0;
  Vector2 _cameraTarget = Vector2.zero();

  BikeSkin get currentSkin => BikeSkin.byId(selectedSkinIdNotifier.value);

  @override
  Color backgroundColor() => neonBackground;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadPersistence();
    await _loadBackdrop();

    camera.viewfinder.zoom = 13.5;
    await _startSession();
  }

  Future<void> _loadPersistence() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      bestScoreNotifier.value = _prefs?.getInt(_prefBestScore) ?? 0;
      totalGemsNotifier.value = _prefs?.getInt(_prefTotalGems) ?? 0;

      final savedUnlocked = _prefs?.getStringList(_prefUnlockedSkins);
      final unlocked = <String>{BikeSkin.catalog.first.id};
      if (savedUnlocked != null) {
        unlocked.addAll(savedUnlocked);
      }
      unlockedSkinsNotifier.value = unlocked;

      final savedSelected = _prefs?.getString(_prefSelectedSkin);
      if (savedSelected != null && unlocked.contains(savedSelected)) {
        selectedSkinIdNotifier.value = savedSelected;
      }
    } catch (_) {
      // Fall back cleanly if shared preferences is unavailable
    }
  }

  Future<void> _loadBackdrop() async {
    try {
      _parallax = await loadParallaxComponent(
        [ParallaxImageData('bg_synthwave.png')],
        baseVelocity: Vector2(8, 0),
        repeat: ImageRepeat.repeatX,
        fill: LayerFill.height,
        alignment: Alignment.bottomLeft,
      );
      camera.backdrop.add(_parallax!);
    } catch (_) {
      // Solid neonBackground remains active if image fails to load
    }
  }

  Future<void> _startSession() async {
    isGameOver = false;
    isPaused = false;
    isHolding = false;
    _flipBonus = 0;
    _distanceScore = 0;
    _trickTimer = 0.0;
    _shakeTimer = 0.0;

    scoreNotifier.value = 0;
    flipsNotifier.value = 0;
    runGemsNotifier.value = 0;
    trickMessageNotifier.value = null;

    trackGenerator = TrackGenerator();
    particleLayer = NeonParticleLayer();
    bike = BikeComponent(
      startPosition: Vector2(4, -1.30),
      skin: currentSkin,
    );

    await world.addAll([trackGenerator, particleLayer, bike]);

    _cameraTarget = Vector2(10, -2.5);
    camera.viewfinder.position = _cameraTarget.clone();
    camera.viewfinder.zoom = 13.5;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_trickTimer > 0) {
      _trickTimer -= dt;
      if (_trickTimer <= 0) {
        trickMessageNotifier.value = null;
      }
    }

    if (!hasStarted) {
      _parallax?.parallax?.baseVelocity = Vector2(10, 0);
      return;
    }

    if (isGameOver || isPaused || !bike.isReady) {
      _parallax?.parallax?.baseVelocity = Vector2.zero();
      return;
    }

    final bikePos = bike.chassisPosition;
    final bikeVel = bike.chassisVelocity;

    // Parallax hızını motosikletin yatay hızıyla senkronize et
    _parallax?.parallax?.baseVelocity =
        Vector2((bikeVel.x * 3.8).clamp(-15.0, 140.0), 0);

    // Mesafe skoru
    final currentDistance = (bikePos.x - 4.0).clamp(0.0, double.infinity);
    final newDistanceScore = (currentDistance * 2.0).floor();
    if (newDistanceScore > _distanceScore) {
      _distanceScore = newDistanceScore;
      _updateTotalScore();
    }

    // Kamera yumuşak takip + hıza göre dinamik zoom
    final speed = bikeVel.length;
    final lookAheadX = (speed * 0.34).clamp(6.0, 14.0);
    final desiredPos = Vector2(bikePos.x + lookAheadX, bikePos.y - 1.2);
    final smoothFactor = (dt * 6.5).clamp(0.0, 1.0);
    _cameraTarget.lerp(desiredPos, smoothFactor);

    final camPos = _cameraTarget.clone();
    if (_shakeTimer > 0) {
      _shakeTimer = math.max(0.0, _shakeTimer - dt);
      final decay = _shakeTimer / 0.35;
      final mag = _shakeIntensity * decay.clamp(0.0, 1.0);
      camPos.x += (_shakeRandom.nextDouble() - 0.5) * 2 * mag;
      camPos.y += (_shakeRandom.nextDouble() - 0.5) * 2 * mag;
    }
    camera.viewfinder.position = camPos;

    final targetZoom = (14.0 - speed * 0.14).clamp(9.8, 13.8);
    camera.viewfinder.zoom =
        lerpDouble(camera.viewfinder.zoom, targetZoom, (dt * 3.0).clamp(0.0, 1.0)) ??
            12.0;
  }

  void _updateTotalScore() {
    final total = _distanceScore + _flipBonus;
    scoreNotifier.value = total;
    if (total > bestScoreNotifier.value) {
      bestScoreNotifier.value = total;
      _prefs?.setInt(_prefBestScore, total);
    }
  }

  void onFlipCompleted(int comboCount) {
    if (isGameOver) return;
    flipsNotifier.value += 1;
    final points = comboCount >= 2 ? 150 : 100;
    _flipBonus += points;
    _updateTotalScore();
    trickMessageNotifier.value =
        comboCount >= 2 ? 'DOUBLE FLIP! +$points' : 'FLIP! +$points';
    _trickTimer = 1.4;
  }

  void onPerfectLanding() {
    if (isGameOver) return;
    _flipBonus += 50;
    _updateTotalScore();
    trickMessageNotifier.value = 'PERFECT! +50';
    _trickTimer = 1.2;
    triggerScreenShake(0.22);
  }

  void onGemCollected(Vector2 worldPos) {
    if (isGameOver) return;
    runGemsNotifier.value += 1;
    totalGemsNotifier.value += 1;
    _prefs?.setInt(_prefTotalGems, totalGemsNotifier.value);
    particleLayer.emitGemBurst(worldPos: worldPos, color: neonBlue);
  }

  void triggerScreenShake(double intensity) {
    _shakeTimer = 0.35;
    _shakeIntensity = intensity;
  }

  void startGame() {
    hasStarted = true;
    overlays.remove(menuOverlayId);
    overlays.remove(garageOverlayId);
    overlays.add(hudOverlayId);
  }

  void openGarage() {
    overlays.remove(menuOverlayId);
    overlays.remove(gameOverOverlayId);
    overlays.add(garageOverlayId);
  }

  void closeGarage() {
    overlays.remove(garageOverlayId);
    if (!hasStarted) {
      overlays.add(menuOverlayId);
    } else if (isGameOver) {
      overlays.add(gameOverOverlayId);
    }
  }

  void togglePause() {
    if (!hasStarted || isGameOver) return;
    isPaused = !isPaused;
    if (isPaused) {
      isHolding = false;
      bike.setAccelerating(false);
      pauseEngine();
      overlays.add(pauseOverlayId);
    } else {
      overlays.remove(pauseOverlayId);
      resumeEngine();
    }
  }

  Future<void> returnToMenu() async {
    if (isPaused) {
      isPaused = false;
      overlays.remove(pauseOverlayId);
      resumeEngine();
    }
    overlays.remove(gameOverOverlayId);
    overlays.remove(hudOverlayId);
    hasStarted = false;

    for (final child in world.children.toList()) {
      child.removeFromParent();
    }
    await _startSession();
    overlays.add(menuOverlayId);
  }

  bool selectOrBuySkin(BikeSkin skin) {
    final unlocked = Set<String>.from(unlockedSkinsNotifier.value);
    if (unlocked.contains(skin.id)) {
      selectedSkinIdNotifier.value = skin.id;
      _prefs?.setString(_prefSelectedSkin, skin.id);
      bike.updateSkin(skin);
      return true;
    }

    if (totalGemsNotifier.value >= skin.price) {
      totalGemsNotifier.value -= skin.price;
      unlocked.add(skin.id);
      unlockedSkinsNotifier.value = unlocked;
      selectedSkinIdNotifier.value = skin.id;

      _prefs?.setInt(_prefTotalGems, totalGemsNotifier.value);
      _prefs?.setStringList(_prefUnlockedSkins, unlocked.toList());
      _prefs?.setString(_prefSelectedSkin, skin.id);

      bike.updateSkin(skin);
      return true;
    }
    return false;
  }

  void triggerGameOver() {
    if (isGameOver) return;
    isGameOver = true;
    isHolding = false;
    bike.setAccelerating(false);
    overlays.add(gameOverOverlayId);
  }

  Future<void> resetGame() async {
    if (isPaused) {
      isPaused = false;
      overlays.remove(pauseOverlayId);
      resumeEngine();
    }
    overlays.remove(gameOverOverlayId);
    if (!overlays.isActive(hudOverlayId)) {
      overlays.add(hudOverlayId);
    }
    hasStarted = true;

    for (final child in world.children.toList()) {
      child.removeFromParent();
    }

    await _startSession();
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!hasStarted || isPaused) return;
    if (isGameOver) {
      resetGame();
      return;
    }
    isHolding = true;
    bike.setAccelerating(true);
  }

  @override
  void onTapUp(TapUpEvent event) {
    isHolding = false;
    if (hasStarted && !isGameOver && !isPaused) {
      bike.setAccelerating(false);
    }
  }

  @override
  void onTapCancel(TapCancelEvent event) {
    isHolding = false;
    if (hasStarted && !isGameOver && !isPaused) {
      bike.setAccelerating(false);
    }
  }

  @override
  void onRemove() {
    scoreNotifier.dispose();
    bestScoreNotifier.dispose();
    flipsNotifier.dispose();
    totalGemsNotifier.dispose();
    runGemsNotifier.dispose();
    trickMessageNotifier.dispose();
    selectedSkinIdNotifier.dispose();
    unlockedSkinsNotifier.dispose();
    super.onRemove();
  }
}
