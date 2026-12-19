
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:last_move/game/ball.dart';

void main() {
  group('Ball movement', () {
    late Ball ball;

    setUp(() {
      ball = Ball(
        position: Vector2(150, 200),
        onHit: () {},
      );
    });

    test('moves to the right', () {
      ball.moveHorizontally(30, 400);

      expect(ball.position.x, 180);
      expect(ball.position.y, 200);
    });

    test('moves to the left', () {
      ball.moveHorizontally(-40, 400);

      expect(ball.position.x, 110);
      expect(ball.position.y, 200);
    });

    test('does not move when there is no horizontal input', () {
      ball.moveHorizontally(0, 400);

      expect(ball.position.x, 150);
      expect(ball.position.y, 200);
    });

    test('cannot move beyond the left boundary', () {
      ball.moveHorizontally(-500, 400);

      expect(ball.position.x, ball.radius);
    });

    test('cannot move beyond the right boundary', () {
      ball.moveHorizontally(500, 400);

      expect(ball.position.x, 400 - ball.radius);
    });

    test('keeps its position when no movement is requested', () {
      ball.moveHorizontally(25, 400);

      final positionAfterMovement = ball.position.x;

      ball.moveHorizontally(0, 400);

      expect(ball.position.x, positionAfterMovement);
    });
  });
}
