
import 'dart:ui' show Color;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart' show TextStyle, FontWeight;

import 'ball.dart';
import 'game_session.dart';
import 'obstacle.dart';

class LastMoveGame extends FlameGame with HasCollisionDetection {
  final GameSession session = GameSession();

  late final TextComponent scoreText;

  @override
  Color backgroundColor() {
    return const Color(0xFF090D16);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    session.start();

    scoreText = TextComponent(
      text: 'SCORE: 0',
      position: Vector2(16, 16),
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Color(0xFF55D6BE),
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    add(scoreText);

    add(
      Ball(
        position: size / 2,
        onHit: handleBallHit,
      ),
    );

    add(
      Obstacle(
        position: Vector2(size.x / 2, size.y * 0.3),
        obstacleSize: Vector2(100, 18),
        onPassed: () {
          session.addScore(1);
        },
      ),
    );

    add(
      Obstacle(
        position: Vector2(size.x / 2, size.y * 0.7),
        obstacleSize: Vector2(100, 18),
        onPassed: () {
          session.addScore(1);
        },
      ),
    );
  }

  void handleBallHit() {
    if (!session.isPlaying) return;

    session.finish();
    overlays.add('gameOver');
    pauseEngine();
  }

  @override
  void update(double dt) {
    super.update(dt);
    session.update(dt);
    scoreText.text = 'SCORE: ${session.score}';
  }
}
