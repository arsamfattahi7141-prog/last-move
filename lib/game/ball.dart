
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';

import 'obstacle.dart';

class Ball extends CircleComponent with CollisionCallbacks {
  final void Function() onHit;

  Ball({
    required Vector2 position,
    required this.onHit,
    Color ballColor = const Color(0xFFF0E8D8),
  }) : super(
          radius: 14,
          position: position,
          anchor: Anchor.center,
          paint: Paint()
            ..color = ballColor
            ..style = PaintingStyle.fill,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox());
  }

  void moveHorizontally(double deltaX, double gameWidth) {
    final newX = position.x + deltaX;

    position.x = newX.clamp(
      radius,
      gameWidth - radius,
    ).toDouble();
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is Obstacle) {
      onHit();
    }
  }
}
