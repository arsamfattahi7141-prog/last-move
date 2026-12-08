import 'dart:ui';

import 'package:flame/game.dart';

import 'game_session.dart';

class LastMoveGame extends FlameGame {
  final GameSession session = GameSession();

  @override
  Color backgroundColor() {
    return const Color(0xFF090D16);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    session.start();
  }

  @override
  void update(double dt) {
    super.update(dt);
    session.update(dt);
  }

  void pauseGame() {
    session.pause();
    pauseEngine();
  }

  void resumeGame() {
    session.resume();
    resumeEngine();
  }

  void endGame() {
    session.finish();
    pauseEngine();
  }
}
