
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flame/collisions.dart';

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
      ),
    );

    add(
      Obstacle(
        position: Vector2(size.x / 2, size.y * 0.3),
        obstacleSize: Vector2(100, 18),
      ),
    );

    add(
      Obstacle(
        position: Vector2(size.x / 2, size.y * 0.7),
        obstacleSize: Vector2(100, 18),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    session.update(dt);
  }
}
