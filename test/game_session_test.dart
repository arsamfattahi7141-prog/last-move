
import 'package:flutter_test/flutter_test.dart';
import 'package:last_move/game/game_session.dart';
import 'package:last_move/game/game_status.dart';

void main() {
  late GameSession session;

  setUp(() {
    session = GameSession();
  });

  test('starts with ready status and stage one', () {
    expect(session.status, GameStatus.ready);
    expect(session.score, 0);
    expect(session.elapsedSeconds, 0);
    expect(session.stage, 1);
    expect(session.scoreInCurrentStage, 0);
    expect(session.scoreToNextStage, 10);
  });

  test('starts a new game', () {
    session.start();

    expect(session.status, GameStatus.playing);
    expect(session.isPlaying, true);
    expect(session.stage, 1);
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

  test('keeps stage one until ten points', () {
    session.start();
    session.addScore(9);

    expect(session.stage, 1);
    expect(session.scoreInCurrentStage, 9);
    expect(session.scoreToNextStage, 1);
  });

  test('moves to stage two after ten points', () {
    session.start();
    session.addScore(10);

    expect(session.stage, 2);
    expect(session.scoreInCurrentStage, 0);
    expect(session.scoreToNextStage, 10);
  });

  test('moves to stage three after twenty points', () {
    session.start();
    session.addScore(20);

    expect(session.stage, 3);
    expect(session.scoreInCurrentStage, 0);
    expect(session.scoreToNextStage, 10);
  });

  test('resets stage and score when a new game starts', () {
    session.start();
    session.addScore(25);

    expect(session.stage, 3);

    session.start();

    expect(session.score, 0);
    expect(session.stage, 1);
    expect(session.scoreInCurrentStage, 0);
    expect(session.scoreToNextStage, 10);
  });

  test('finishes the game', () {
    session.start();
    session.finish();

    expect(session.status, GameStatus.gameOver);
    expect(session.isPlaying, false);
  });
}
