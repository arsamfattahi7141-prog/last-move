
import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/game.dart';

class Obstacle extends RectangleComponent
    with HasGameReference<FlameGame> {
  static const double horizontalMargin = 60;

  static final Random _random = Random();
  static int _spawnSequence = 0;

  final void Function()? onPassed;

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
    _speed = value.clamp(180, 600).toDouble();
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

  double _getNextHorizontalPosition() {
    final gameWidth = game.size.x;
    final halfWidth = size.x / 2;

    final minX = max(horizontalMargin, halfWidth);
    final maxX = min(
      gameWidth - horizontalMargin,
      gameWidth - halfWidth,
    );

    if (maxX <= minX) {
      return gameWidth / 2;
    }

    _spawnSequence++;

    // هر سومین بار مانع در مسیر مرکزی ظاهر می‌شود.
    if (_spawnSequence % 3 == 0) {
      return gameWidth / 2;
    }

    return minX + _random.nextDouble() * (maxX - minX);
  }

  @override
  void update(double dt) {
    super.update(dt);

    position.y += _speed * dt;

    if (position.y > game.size.y + size.y) {
      position.y = -size.y;
      position.x = _getNextHorizontalPosition();

      onPassed?.call();
    }
  }
}
