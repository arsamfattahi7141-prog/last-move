
import 'package:flutter/material.dart';

import 'game_screen.dart';

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  static const Color accent = Color(0xFF55D6BE);
  static const Color background = Color(0xFF090D16);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const Icon(
                Icons.bolt_rounded,
                color: accent,
                size: 78,
              ),
              const SizedBox(height: 16),
              const Text(
                'LAST MOVE',
                style: TextStyle(
                  color: accent,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'A game by aVaJ.LaB',
                style: TextStyle(color: Colors.white54),
              ),
              const Spacer(),
              _menuButton(
                icon: Icons.play_arrow_rounded,
                title: 'شروع بازی',
                onTap: (context) {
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
                onTap: null,
              ),
              const SizedBox(height: 12),
              _menuButton(
                icon: Icons.storefront_outlined,
                title: 'فروشگاه',
                onTap: null,
              ),
              const SizedBox(height: 12),
              _menuButton(
                icon: Icons.settings_outlined,
                title: 'تنظیمات',
                onTap: null,
              ),
              const Spacer(),
              const Text(
                'VERSION 1.0.0',
                style: TextStyle(
                  color: Colors.white30,
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _menuButton({
    required IconData icon,
    required String title,
    required void Function(BuildContext context)? onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: OutlinedButton.icon(
        onPressed: onTap == null ? null : () => onTap(context),
        icon: Icon(
          icon,
          color: onTap == null ? Colors.white24 : accent,
        ),
        label: Text(title),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white24,
          side: BorderSide(
            color: onTap == null
                ? Colors.white12
                : accent.withValues(alpha: 0.4),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
