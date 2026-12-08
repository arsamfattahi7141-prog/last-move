
import 'dart:ui';

import 'package:flame/game.dart';

import 'ball.dart';
import 'game_session.dart';
import 'obstacle.dart';

class LastMoveGame extends FlameGame with HasCollisionDetection {
  final GameSession session = GameSession();

  @override
  Color backgroundColor() {
    return const Color(0xFF090D16);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    session.start();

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
  }
}
