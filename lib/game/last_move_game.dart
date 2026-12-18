
import 'dart:async';
import 'dart:math';
import 'dart:ui' show Color, Paint;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart' show TextStyle, FontWeight;
import 'package:flutter/services.dart';

import '../services/save_service.dart';
import '../services/mission_service.dart';
import '../services/ad_service.dart';
import '../services/ad_service_factory.dart';
import 'skin_catalog.dart';
import 'ball.dart';
import 'game_session.dart';
import 'game_status.dart';
import 'obstacle.dart';

class LastMoveGame extends FlameGame with HasCollisionDetection {
  final GameSession session = GameSession();
  final SaveService _saveService = SaveService();
  final MissionService _missionService = MissionService();

  AdService? _adService;

  late final TextComponent scoreText;
  late final TextComponent stageText;

  Ball? _ball;

  double _difficultyTimer = 0;
  double _currentSpeed = 300;

  int _currentStage = 1;

  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  @override
  Color backgroundColor() {
    return const Color(0xFF35383A);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    session.start();

    final savedData = await _saveService.load();

    _soundEnabled = savedData.soundEnabled;
    _vibrationEnabled = savedData.vibrationEnabled;

    try {
      _adService = await AdServiceFactory().create();
    } catch (_) {
      // خطای تبلیغات نباید مانع اجرای بازی شود.
    }

    final selectedSkin = SkinCatalog.getById(
      savedData.selectedSkinId,
    );

    add(
      RectangleComponent(
        position: Vector2(size.x * 0.08, size.y / 2),
        size: Vector2(5, size.y),
        anchor: Anchor.center,
        paint: Paint()..color = const Color(0xFF77766F),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(size.x * 0.92, size.y / 2),
        size: Vector2(5, size.y),
        anchor: Anchor.center,
        paint: Paint()..color = const Color(0xFF77766F),
      ),
    );

    for (var i = 0; i < 6; i++) {
      add(
        RectangleComponent(
          position: Vector2(
            size.x / 2,
            size.y * (0.12 + i * 0.16),
          ),
          size: Vector2(4, 38),
          anchor: Anchor.center,
          paint: Paint()..color = const Color(0xFFB8B5AA),
        ),
      );
    }

    scoreText = TextComponent(
      text: 'SCORE: 0',
      position: Vector2(16, 16),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFF0E8D8),
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    stageText = TextComponent(
      text: 'STAGE: 1',
      position: Vector2(17, 47),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFFC5AA75),
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    add(scoreText);
    add(stageText);

    _ball = Ball(
      position: Vector2(size.x / 2, size.y * 0.78),
      onHit: handleBallHit,
      ballColor: selectedSkin.color,
    );

    add(_ball!);

    add(
      Obstacle(
        position: Vector2(size.x / 2, size.y * 0.25),
        obstacleSize: Vector2(100, 18),
        onPassed: () {
          session.addScore(1);
        },
      ),
    );

    add(
      Obstacle(
        position: Vector2(size.x / 2, size.y * 0.55),
        obstacleSize: Vector2(100, 18),
        onPassed: () {
          session.addScore(1);
        },
      ),
    );

    overlays.add('pauseButton');
  }

  @override
  void onRemove() {
    final service = _adService;
    _adService = null;

    if (service != null) {
      unawaited(service.dispose());
    }

    super.onRemove();
  }

  void moveBall(double deltaX) {
    if (!session.isPlaying) return;
    _ball?.moveHorizontally(deltaX, size.x);
  }

  void pauseGame() {
    if (!session.isPlaying) return;

    session.pause();
    overlays.remove('pauseButton');
    overlays.add('paused');
    pauseEngine();
  }

  void resumeGame() {
    if (session.status != GameStatus.paused) return;

    overlays.remove('paused');
    session.resume();
    overlays.add('pauseButton');
    resumeEngine();
  }

  void _playHitFeedback() {
    if (_soundEnabled) {
      unawaited(
        SystemSound.play(SystemSoundType.click),
      );
    }

    if (_vibrationEnabled) {
      unawaited(
        HapticFeedback.mediumImpact(),
      );
    }
  }

  void handleBallHit() {
    if (!session.isPlaying) return;

    _playHitFeedback();

    session.finish();
    overlays.remove('paused');
    overlays.remove('pauseButton');
    overlays.add('gameOver');
    pauseEngine();

    unawaited(_saveGameResult());
  }

  Future<void> _saveGameResult() async {
    try {
      await _missionService.recordGameResult(
        score: session.score,
      );
    } catch (_) {
      // خطای ذخیره‌سازی نباید صفحه پایان بازی را متوقف کند.
    }

    try {
      await _adService?.onGameCompleted();
    } catch (_) {
      // خطای تبلیغات نباید روی نتیجه بازی اثر بگذارد.
    }
  }

  void _updateStage() {
    final newStage = (session.score ~/ 10) + 1;

    if (newStage == _currentStage) return;

    _currentStage = newStage;

    // با ورود به هر مرحله، سرعت کمی افزایش پیدا می‌کند.
    _currentSpeed = min(_currentSpeed + 25, 600);

    stageText.text = 'STAGE: $_currentStage';
  }

  void _checkObstacleCollisions() {
    final ball = _ball;
    if (ball == null || !session.isPlaying) return;

    for (final component in children) {
      if (component is! Obstacle) continue;

      final closestX = ball.position.x.clamp(
        component.position.x - component.size.x / 2,
        component.position.x + component.size.x / 2,
      );

      final closestY = ball.position.y.clamp(
        component.position.y - component.size.y / 2,
        component.position.y + component.size.y / 2,
      );

      final dx = ball.position.x - closestX;
      final dy = ball.position.y - closestY;

      if ((dx * dx) + (dy * dy) <= ball.radius * ball.radius) {
        handleBallHit();
        return;
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!session.isPlaying) return;

    session.update(dt);

    _difficultyTimer += dt;

    if (_difficultyTimer >= 5) {
      _difficultyTimer -= 5;
      _currentSpeed = min(_currentSpeed + 20, 600);
    }

    _updateStage();

    for (final component in children) {
      if (component is Obstacle) {
        component.setSpeed(_currentSpeed);
      }
    }

    _checkObstacleCollisions();

    scoreText.text = 'SCORE: ${session.score}';
  }
}

