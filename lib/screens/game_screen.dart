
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
  static const Color background = Color(0xFF171918);
  static const Color panel = Color(0xFF252824);
  static const Color accent = Color(0xFFC5AA75);
  static const Color cream = Color(0xFFF2EBDD);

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
                details.delta.dx *
                    scale *
                    _controlSensitivity,
              );
            },
            child: GameWidget<LastMoveGame>(
              game: game,
              overlayBuilderMap: {
                'gameOver': (context, game) {
                  return Center(
                    child: Container(
                      margin: const EdgeInsets.all(26),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: panel,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.65),
                          width: 1.3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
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
                                width: 1.2,
                              ),
                            ),
                            child: const Icon(
                              Icons.sports_esports_rounded,
                              color: accent,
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
                                  '${game.session.score}',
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
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: restartGame,
                              icon: const Icon(
                                Icons.refresh_rounded,
                              ),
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
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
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
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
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
                },
              },
            ),
          );
        },
      ),
    );
  }
}
