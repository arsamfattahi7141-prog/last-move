
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:last_move/game/ball.dart';
import 'package:last_move/game/obstacle.dart';

void main() {
  group('Ball and obstacle collision callback', () {
    test('calls hit callback when collision starts with obstacle', () {
      var hitCount = 0;

      final ball = Ball(
        position: Vector2(150, 200),
        onHit: () {
          hitCount++;
        },
      );

      final obstacle = Obstacle(
        position: Vector2(150, 200),
        obstacleSize: Vector2(100, 18),
      );

      ball.onCollisionStart(
        <Vector2>{},
        obstacle,
      );

      expect(hitCount, 1);
    });

    test('does not call hit callback for a non-obstacle component', () {
      var hitCount = 0;

      final ball = Ball(
        position: Vector2(150, 200),
        onHit: () {
          hitCount++;
        },
      );

      final otherComponent = PositionComponent(
        position: Vector2(150, 200),
      );

      ball.onCollisionStart(
        <Vector2>{},
        otherComponent,
      );

      expect(hitCount, 0);
    });
  });
}
