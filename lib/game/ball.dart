
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/collisions.dart';

import 'obstacle.dart';

class Ball extends CircleComponent
    with
        DragCallbacks,
        CollisionCallbacks,
        HasGameReference<FlameGame> {
  final void Function() onHit;

  Ball({
    required Vector2 position,
    required this.onHit,
  }) : super(
          radius: 14,
          position: position,
          anchor: Anchor.center,
          paint: Paint()..color = const Color(0xFF55D6BE),
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox());
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    final newX = position.x + event.localDelta.x;

    position.x = newX.clamp(
      radius,
      game.size.x - radius,
    );
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is Obstacle) {
      onHit();
      game.pauseEngine();
    }
  }
}
