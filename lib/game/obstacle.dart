
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';

class Obstacle extends RectangleComponent {
  Obstacle({
    required Vector2 position,
    required Vector2 obstacleSize,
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
}

