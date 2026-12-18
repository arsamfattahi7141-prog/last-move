
import 'game_status.dart';

class GameSession {
  static const int scoresPerStage = 10;

  GameStatus _status = GameStatus.ready;
  int _score = 0;
  double _elapsedSeconds = 0;

  GameStatus get status => _status;
  int get score => _score;
  double get elapsedSeconds => _elapsedSeconds;

  int get stage => (_score ~/ scoresPerStage) + 1;

  int get scoreInCurrentStage => _score % scoresPerStage;

  int get scoreToNextStage =>
      scoresPerStage - scoreInCurrentStage;

  bool get isPlaying => _status == GameStatus.playing;

  void start() {
    _score = 0;
    _elapsedSeconds = 0;
    _status = GameStatus.playing;
  }

  void pause() {
    if (!isPlaying) return;
    _status = GameStatus.paused;
  }

  void resume() {
    if (_status != GameStatus.paused) return;
    _status = GameStatus.playing;
  }

  void update(double deltaTime) {
    if (!isPlaying || deltaTime <= 0) return;
    _elapsedSeconds += deltaTime;
  }

  void addScore(int amount) {
    if (!isPlaying || amount <= 0) return;
    _score += amount;
  }

  void finish() {
    if (_status == GameStatus.gameOver) return;
    _status = GameStatus.gameOver;
  }
}
