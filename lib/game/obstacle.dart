
import 'dart:math';
import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';

class Obstacle extends RectangleComponent
    with HasGameReference<FlameGame> {
  static const double horizontalMargin = 60;

  static final Random _random = Random();

  final void Function()? onPassed;

  double _speed = 300;

  late final RectangleComponent _leftSupport;
  late final RectangleComponent _rightSupport;
  late final RectangleComponent _highlight;
  late final RectangleComponent _lowerEdge;

  Obstacle({
    required Vector2 position,
    required Vector2 obstacleSize,
    this.onPassed,
  }) : super(
          position: position,
          size: obstacleSize,
          anchor: Anchor.center,
          paint: Paint()..color = const Color(0xFF35464A),
        );

  void setSpeed(double value) {
    _speed = value.clamp(180, 600).toDouble();
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _leftSupport = RectangleComponent(
      position: Vector2(size.x * 0.09, size.y / 2),
      size: Vector2(size.x * 0.09, size.y * 1.35),
      anchor: Anchor.center,
      paint: Paint()..color = const Color(0xFFFFB45C),
    );

    _rightSupport = RectangleComponent(
      position: Vector2(size.x * 0.91, size.y / 2),
      size: Vector2(size.x * 0.09, size.y * 1.35),
      anchor: Anchor.center,
      paint: Paint()..color = const Color(0xFFFFB45C),
    );

    _highlight = RectangleComponent(
      position: Vector2(size.x / 2, size.y * 0.22),
      size: Vector2(size.x * 0.72, 2.5),
      anchor: Anchor.center,
      paint: Paint()..color = const Color(0xFF55D6BE),
    );

    _lowerEdge = RectangleComponent(
      position: Vector2(size.x / 2, size.y * 0.82),
      size: Vector2(size.x * 0.82, 1.5),
      anchor: Anchor.center,
      paint: Paint()..color = const Color(0xFF718589),
    );

    add(_leftSupport);
    add(_rightSupport);
    add(_highlight);
    add(_lowerEdge);
    add(RectangleHitbox());
  }

  void _updateVisuals() {
    _leftSupport
      ..position = Vector2(size.x * 0.09, size.y / 2)
      ..size = Vector2(size.x * 0.09, size.y * 1.35);

    _rightSupport
      ..position = Vector2(size.x * 0.91, size.y / 2)
      ..size = Vector2(size.x * 0.09, size.y * 1.35);

    _highlight
      ..position = Vector2(size.x / 2, size.y * 0.22)
      ..size = Vector2(size.x * 0.72, 2.5);

    _lowerEdge
      ..position = Vector2(size.x / 2, size.y * 0.82)
      ..size = Vector2(size.x * 0.82, 1.5);
  }

  Vector2 _getNextObstacleSize() {
    final width = 76 + _random.nextDouble() * 76;
    final height = 14 + _random.nextDouble() * 12;

    return Vector2(width, height);
  }

  double _getNextHorizontalPosition() {
    final gameWidth = game.size.x;
    final halfWidth = size.x / 2;

    final minX = max(horizontalMargin, halfWidth);
    final maxX = min(
      gameWidth - horizontalMargin,
      gameWidth - halfWidth,
    );

    if (maxX <= minX) {
      return gameWidth / 2;
    }

    return minX + _random.nextDouble() * (maxX - minX);
  }

  void _prepareNextObstacle() {
    size = _getNextObstacleSize();
    position.x = _getNextHorizontalPosition();

    _updateVisuals();
  }

  @override
  void update(double dt) {
    super.update(dt);

    position.y += _speed * dt;

    if (position.y > game.size.y + size.y) {
      position.y = -size.y;
      _prepareNextObstacle();
      onPassed?.call();
    }
  }
}
