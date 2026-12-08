
import 'dart:ui';

import 'package:flame/components.dart';

class Ball extends CircleComponent {
  Ball({
    required Vector2 position,
  }) : super(
          radius: 14,
          position: position,
          anchor: Anchor.center,
          paint: Paint()..color = const Color(0xFF55D6BE),
        );
}
