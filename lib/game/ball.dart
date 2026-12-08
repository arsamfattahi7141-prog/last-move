
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

class Ball extends CircleComponent
    with DragCallbacks, HasGameReference<FlameGame> {
  Ball({
    required Vector2 position,
  }) : super(
          radius: 14,
          position: position,
          anchor: Anchor.center,
          paint: Paint()..color = const Color(0xFF55D6BE),
        );

  @override
  void onDragUpdate(DragUpdateEvent event) {
    final newX = position.x + event.localDelta.x;

    position.x = newX.clamp(
      radius,
      game.size.x - radius,
    );
  }
}
