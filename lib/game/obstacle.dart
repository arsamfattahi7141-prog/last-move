
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/game.dart';

class Obstacle extends RectangleComponent
    with HasGameReference<FlameGame> {
  static const double speed = 180;

  final VoidCallback? onPassed;

  Obstacle({
    required Vector2 position,
    required Vector2 obstacleSize,
    this.onPassed,
  }) : super(
          position: position,
          size: obstacleSize,
          anchor: Anchor.center,
          paint: Paint()..color = const Color(0xFF6C8CFF),
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);

    position.y += speed * dt;

    if (position.y > game.size.y + size.y) {
      position.y = -size.y;
      onPassed?.call();
    }
  }
}
