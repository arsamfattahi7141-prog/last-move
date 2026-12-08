
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

class Ball extends CircleComponent with DragCallbacks {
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
    position.x += event.localDelta.x;
  }
}

