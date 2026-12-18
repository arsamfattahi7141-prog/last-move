
import 'package:flutter/material.dart';

import 'game_screen.dart';
import 'records_screen.dart';
import 'shop_screen.dart';
import 'missions_screen.dart';
import 'settings_screen.dart';

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  static const Color accent = Color(0xFFB8A77A);
  static const Color background = Color(0xFF292B2C);
  static const Color panel = Color(0xFF35383A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          color: panel,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.sports_basketball_rounded,
                          color: accent,
                          size: 58,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'LAST MOVE',
                        style: TextStyle(
                          color: Color(0xFFF0E8D8),
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'A game by aVaJ.LaB',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 13,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _menuButton(
                        icon: Icons.play_arrow_rounded,
                        title: 'شروع بازی',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const GameScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _menuButton(
                        icon: Icons.emoji_events_outlined,
                        title: 'رکوردها',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const RecordsScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _menuButton(
                        icon: Icons.storefront_outlined,
                        title: 'فروشگاه',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ShopScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _menuButton(
                        icon: Icons.assignment_outlined,
                        title: 'مأموریت‌های روزانه',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const MissionsScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _menuButton(
                        icon: Icons.settings_outlined,
                        title: 'تنظیمات',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'VERSION 1.0.0',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'aVaJ.LaB',
                        style: TextStyle(
                          color: accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  static Widget _menuButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(
          Icons.circle,
          color: accent,
          size: 0,
        ),
        label: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: accent),
            const SizedBox(width: 10),
            Text(title),
          ],
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: panel,
          foregroundColor: const Color(0xFFF0E8D8),
          side: BorderSide(
            color: accent.withValues(alpha: 0.45),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
