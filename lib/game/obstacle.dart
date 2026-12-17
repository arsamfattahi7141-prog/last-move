import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart' show VoidCallback;

class Obstacle extends RectangleComponent
    with HasGameReference<FlameGame> {
  static const double horizontalMargin = 60;

  static final Random _random = Random();

  final VoidCallback? onPassed;

  double _speed = 300;

  Obstacle({
    required Vector2 position,
    required Vector2 obstacleSize,
    this.onPassed,
  }) : super(
          position: position,
          size: obstacleSize,
          anchor: Anchor.center,
          paint: Paint()..color = const Color(0xFFB49A62),
        );

  void setSpeed(double value) {
    _speed = value;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    add(
      RectangleComponent(
        position: Vector2(size.x * 0.25, size.y / 2),
        size: Vector2(size.x * 0.12, size.y * 0.7),
        anchor: Anchor.center,
        paint: Paint()..color = const Color(0xFF393A38),
      ),
    );

    add(
      RectangleComponent(
        position: Vector2(size.x * 0.75, size.y / 2),
        size: Vector2(size.x * 0.12, size.y * 0.7),
        anchor: Anchor.center,
        paint: Paint()..color = const Color(0xFF393A38),
      ),
    );

    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);

    position.y += _speed * dt;

    if (position.y > game.size.y + size.y) {
      position.y = -size.y;

      final halfWidth = size.x / 2;

      final minX = max(
        horizontalMargin,
        halfWidth,
      );

      final maxX = min(
        game.size.x - horizontalMargin,
        game.size.x - halfWidth,
      );

      if (maxX > minX) {
        position.x = minX +
            _random.nextDouble() * (maxX - minX);
      } else {
        position.x = game.size.x / 2;
      }

      onPassed?.call();
    }
  }
}
