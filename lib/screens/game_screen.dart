
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../game/last_move_game.dart';
import '../services/save_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const Color background = Color(0xFF171D20);
  static const Color panel = Color(0xFF263438);
  static const Color accent = Color(0xFF55D6BE);
  static const Color orange = Color(0xFFFFB45C);
  static const Color cream = Color(0xFFE8E9DF);

  late LastMoveGame game;

  double _controlSensitivity = 1.0;
  bool _settingsLoaded = false;

  @override
  void initState() {
    super.initState();
    game = LastMoveGame();
    _loadControlSettings();
  }

  Future<void> _loadControlSettings() async {
    try {
      final data = await SaveService().load();

      if (!mounted) return;

      setState(() {
        _controlSensitivity =
            data.controlSensitivity.clamp(0.5, 2.0).toDouble();
        _settingsLoaded = true;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _settingsLoaded = true;
      });
    }
  }

  void restartGame() {
    setState(() {
      game = LastMoveGame();
    });
  }

  Widget _buildPauseOverlay(
    BuildContext context,
    LastMoveGame currentGame,
  ) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(28),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: panel.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: accent.withValues(alpha: 0.65),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.13),
                shape: BoxShape.circle,
                border: Border.all(
                  color: accent.withValues(alpha: 0.5),
                ),
              ),
              child: const Icon(
                Icons.pause_rounded,
                color: accent,
                size: 42,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'GAME PAUSED',
              style: TextStyle(
                color: cream,
                fontSize: 26,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'بازی متوقف شده است',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: background,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: currentGame.resumeGame,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text(
                  'ادامه بازی',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: cream,
                  side: BorderSide(
                    color: orange.withValues(alpha: 0.65),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: restartGame,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('شروع مجدد'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: cream,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.home_rounded),
                label: const Text('بازگشت به منو'),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'LAST MOVE  •  aVaJ.LaB',
              style: TextStyle(
                color: Colors.white30,
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay(
    BuildContext context,
    LastMoveGame currentGame,
  ) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(26),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: panel.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: orange.withValues(alpha: 0.65),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: orange.withValues(alpha: 0.13),
                shape: BoxShape.circle,
                border: Border.all(
                  color: orange.withValues(alpha: 0.5),
                  width: 1.2,
                ),
              ),
              child: const Icon(
                Icons.sports_esports_rounded,
                color: orange,
                size: 38,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'GAME OVER',
              style: TextStyle(
                color: cream,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'این بار تموم شد؛ دوباره امتحان کن!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white60,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 17,
              ),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: accent.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'امتیاز این دور',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${currentGame.session.score}',
                    style: const TextStyle(
                      color: accent,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: background,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: restartGame,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text(
                  'تلاش مجدد',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: cream,
                  side: BorderSide(
                    color: accent.withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(
                  Icons.home_rounded,
                  size: 19,
                ),
                label: const Text(
                  'بازگشت به منو',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'LAST MOVE  •  aVaJ.LaB',
              style: TextStyle(
                color: Colors.white30,
                fontSize: 9,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (details) {
              if (!_settingsLoaded ||
                  constraints.maxWidth <= 0 ||
                  game.size.x <= 0) {
                return;
              }

              final scale = game.size.x / constraints.maxWidth;

              game.moveBall(
                details.delta.dx * scale * _controlSensitivity,
              );
            },
            child: GameWidget<LastMoveGame>(
              game: game,
              overlayBuilderMap: {
                'pauseButton': (context, currentGame) {
                  return Align(
                    alignment: Alignment.topRight,
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: 12,
                          right: 16,
                        ),
                        child: Material(
                          color: panel.withValues(alpha: 0.94),
                          shape: const CircleBorder(),
                          child: IconButton(
                            tooltip: 'توقف بازی',
                            onPressed: currentGame.pauseGame,
                            icon: const Icon(
                              Icons.pause_rounded,
                              color: accent,
                              size: 27,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                'paused': (context, currentGame) {
                  return _buildPauseOverlay(context, currentGame);
                },
                'gameOver': (context, currentGame) {
                  return _buildGameOverOverlay(context, currentGame);
                },
              },
            ),
          );
        },
      ),
    );
  }
}
