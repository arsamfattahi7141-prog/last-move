
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/collisions.dart';

import 'obstacle.dart';
import 'trail_catalog.dart';

class Ball extends CircleComponent with CollisionCallbacks {
  final void Function() onHit;
  final TrailData trail;

  Ball({
    required Vector2 position,
    required this.onHit,
    Color ballColor = const Color(0xFF55D6BE),
    TrailData? trail,
  })  : trail = trail ?? TrailCatalog.getById('none'),
        super(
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
    final oldPosition = position.clone();

    final newX = position.x + deltaX;

    position.x = newX.clamp(
      radius,
      gameWidth - radius,
    ).toDouble();

    if (deltaX != 0 &&
        position.x != oldPosition.x &&
        trail.id != 'none' &&
        trail.lifetime > 0) {
      final movementDirection = position.x - oldPosition.x;

      final particlePosition = oldPosition.clone()
        ..x -= movementDirection.sign * 3;

      parent?.add(
        TrailParticle(
          position: particlePosition,
          trail: trail,
        ),
      );
    }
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

class TrailParticle extends CircleComponent {
  final TrailData trail;

  double _age = 0;

  TrailParticle({
    required Vector2 position,
    required this.trail,
  }) : super(
          radius: trail.particleRadius,
          position: position,
          anchor: Anchor.center,
          paint: Paint()
            ..color = trail.color
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              trail.particleRadius * 1.5,
            ),
          priority: -1,
        );

  @override
  void update(double dt) {
    super.update(dt);

    _age += dt;

    if (trail.lifetime <= 0 || _age >= trail.lifetime) {
      removeFromParent();
      return;
    }

    final progress = (_age / trail.lifetime).clamp(0.0, 1.0);

    paint.color = trail.color.withValues(
      alpha: 1.0 - progress,
    );

    scale = Vector2.all(1.0 - (progress * 0.65));
  }
}
