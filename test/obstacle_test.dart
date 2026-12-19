
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import 'package:last_move/game/ball.dart';
import 'package:last_move/game/obstacle.dart';

class CollisionTestGame extends FlameGame
    with HasCollisionDetection {
  int hitCount = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    add(
      Ball(
        position: Vector2(150, 200),
        onHit: () {
          hitCount++;
        },
      ),
    );

    add(
      Obstacle(
        position: Vector2(150, 200),
        obstacleSize: Vector2(100, 18),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ball detects collision with an obstacle', (
    tester,
  ) async {
    final game = CollisionTestGame();

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 300,
          height: 600,
          child: GameWidget(game: game),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(game.hitCount, greaterThan(0));

    game.pauseEngine();
  });
}
