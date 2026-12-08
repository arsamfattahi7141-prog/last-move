import 'package:flutter_test/flutter_test.dart';
import 'package:last_move/game/game_session.dart';
import 'package:last_move/game/game_status.dart';

void main() {
  late GameSession session;

  setUp(() {
    session = GameSession();
  });

  test('starts with ready status', () {
    expect(session.status, GameStatus.ready);
    expect(session.score, 0);
    expect(session.elapsedSeconds, 0);
  });

  test('starts a new game', () {
    session.start();

    expect(session.status, GameStatus.playing);
    expect(session.isPlaying, true);
  });

  test('pauses and resumes the game', () {
    session.start();
    session.pause();

    expect(session.status, GameStatus.paused);

    session.resume();

    expect(session.status, GameStatus.playing);
  });

  test('updates elapsed time only while playing', () {
    session.start();
    session.update(2.5);

    expect(session.elapsedSeconds, 2.5);

    session.pause();
    session.update(3);

    expect(session.elapsedSeconds, 2.5);
  });

  test('adds score only while playing', () {
    session.start();
    session.addScore(100);

    expect(session.score, 100);

    session.pause();
    session.addScore(50);

    expect(session.score, 100);
  });

  test('finishes the game', () {
    session.start();
    session.finish();

    expect(session.status, GameStatus.gameOver);
    expect(session.isPlaying, false);
  });
}
