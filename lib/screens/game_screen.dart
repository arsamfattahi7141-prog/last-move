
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
      backgroundColor: const Color(0xFF35383A),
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
                      margin: const EdgeInsets.all(28),
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: const Color(0xFF292B2C),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFB8A77A),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'GAME OVER',
                            style: TextStyle(
                              color: Color(0xFFF0E8D8),
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'امتیاز: ${game.session.score}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFB8A77A),
                                foregroundColor: const Color(0xFF242424),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              onPressed: restartGame,
                              child: const Text('تلاش مجدد'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFF0E8D8),
                                side: const BorderSide(
                                  color: Color(0xFF77766F),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: const Text('بازگشت به منو'),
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
