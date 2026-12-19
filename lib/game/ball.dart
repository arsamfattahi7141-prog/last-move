
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';

import 'obstacle.dart';

class Ball extends CircleComponent with CollisionCallbacks {
  final void Function() onHit;

  Ball({
    required Vector2 position,
    required this.onHit,
    Color ballColor = const Color(0xFF55D6BE),
  }) : super(
          radius: 14,
          position: position,
          anchor: Anchor.center,
          paint: Paint()
            ..shader = Gradient.radial(
              const Offset(-5, -6),
              24,
              [
                const Color(0xFFFFFFFF),
                ballColor,
                Color.lerp(
                  ballColor,
                  const Color(0xFF102A28),
                  0.38,
                )!,
              ],
              const [0.0, 0.48, 1.0],
            ),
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
