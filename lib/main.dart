
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'game/last_move_game.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LastMoveApp());
}

class LastMoveApp extends StatelessWidget {
  const LastMoveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Last Move',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090D16),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF55D6BE),
          surface: Color(0xFF151D2C),
        ),
        useMaterial3: true,
      ),
      home: const GameShell(),
    );
  }
}

class GameShell extends StatelessWidget {
  const GameShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          GameWidget(game: LastMoveGame()),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                const Text(
                  'LAST MOVE',
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 5,
                    color: Color(0xFF55D6BE),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'A game by aVaJ.LaB',
                  style: TextStyle(
                    fontSize: 14,
                    letterSpacing: 1.5,
                    color: Colors.white70,
                  ),
                ),
                const Spacer(),
                Container(
                  margin: const EdgeInsets.only(bottom: 28),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF151D2C),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF55D6BE),
                    ),
                  ),
                  child: const Text(
                    'نسخه اولیه در حال ساخت است',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
