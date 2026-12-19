
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../game/last_move_game.dart';
import '../widgets/ad_banner_slot.dart';
import 'game_screen.dart';
import 'records_screen.dart';
import 'shop_screen.dart';
import 'missions_screen.dart';
import 'settings_screen.dart';

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  static const Color accent = Color(0xFF55D6BE);
  static const Color orange = Color(0xFFFFB45C);
  static const Color cream = Color(0xFFE8E9DF);

  late final LastMoveGame _previewGame;

  @override
  void initState() {
    super.initState();
    _previewGame = LastMoveGame(previewMode: true);
  }

  void _startGame() {
    _previewGame.pauseEngine();

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const GameScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF171D20),
      body: Stack(
        children: [
          Positioned.fill(
            child: GameWidget<LastMoveGame>(
              game: _previewGame,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF101719).withValues(alpha: 0.60),
                    Colors.transparent,
                    const Color(0xFF101719).withValues(alpha: 0.88),
                  ],
                  stops: const [0, 0.42, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'aVaJ.LaB',
                        style: TextStyle(
                          color: accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Text(
                          'ARCADE GAME',
                          style: TextStyle(
                            color: cream,
                            fontSize: 10,
                            letterSpacing: 1.3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 75),
                  const Text(
                    'LAST MOVE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: cream,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                      shadows: [
                        Shadow(
                          color: Colors.black87,
                          blurRadius: 18,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'EVERY MOVE COUNTS',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 115),
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: const Color(0xFF11191B)
                          .withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'آماده‌ای رکورد جدیدی ثبت کنی؟',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: cream,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          height: 57,
                          child: ElevatedButton.icon(
                            onPressed: _startGame,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: const Color(0xFF102321),
                              elevation: 5,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(
                              Icons.play_arrow_rounded,
                              size: 30,
                            ),
                            label: const Text(
                              'شروع بازی',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _smallButton(
                                'فروشگاه',
                                Icons.shopping_bag_outlined,
                                () => _open(const ShopScreen()),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _smallButton(
                                'رکوردها',
                                Icons.emoji_events_outlined,
                                () => _open(const RecordsScreen()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _wideButton(
                          'مأموریت‌های روزانه',
                          Icons.flag_outlined,
                          () => _open(const MissionsScreen()),
                        ),
                        const SizedBox(height: 10),
                        _wideButton(
                          'تنظیمات',
                          Icons.tune_rounded,
                          () => _open(const SettingsScreen()),
                        ),
                      ],
                    ),
                  ),
                  const AdBannerSlot(placement: 'menu'),
                  const SizedBox(height: 18),
                  const Text(
                    'POWERED BY aVaJ.LaB',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 10,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _open(Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => page,
      ),
    );
  }

  Widget _smallButton(
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: const Color(0xFF263438).withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Column(
            children: [
              Icon(icon, color: orange, size: 25),
              const SizedBox(height: 7),
              Text(
                title,
                style: const TextStyle(
                  color: cream,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wideButton(
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: const Color(0xFF263438).withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 14,
          ),
          child: Row(
            children: [
              Icon(icon, color: accent, size: 23),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: cream,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: accent,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
