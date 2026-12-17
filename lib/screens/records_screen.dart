import 'package:flutter/material.dart';

import '../game/game_save_data.dart';
import '../services/save_service.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final SaveService _saveService = SaveService();

  late Future<GameSaveData> _recordsFuture;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  void _loadRecords() {
    _recordsFuture = _saveService.load();
  }

  Future<void> _refreshRecords() async {
    setState(_loadRecords);
    await _recordsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF292B2C),
      appBar: AppBar(
        title: const Text('رکوردهای من'),
        backgroundColor: const Color(0xFF292B2C),
      ),
      body: FutureBuilder<GameSaveData>(
        future: _recordsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFB8A77A),
              ),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'خطا در خواندن اطلاعات',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final data = snapshot.data ?? const GameSaveData();

          return RefreshIndicator(
            color: const Color(0xFFB8A77A),
            onRefresh: _refreshRecords,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFFB8A77A),
                  size: 80,
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'آمار بازی',
                    style: TextStyle(
                      color: Color(0xFFF0E8D8),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                _recordCard(
                  icon: Icons.emoji_events_outlined,
                  title: 'بالاترین امتیاز',
                  value: '${data.highScore}',
                ),
                const SizedBox(height: 14),
                _recordCard(
                  icon: Icons.sports_esports_outlined,
                  title: 'تعداد بازی‌ها',
                  value: '${data.gamesPlayed}',
                ),
                const SizedBox(height: 14),
                _recordCard(
                  icon: Icons.monetization_on_outlined,
                  title: 'مجموع سکه‌ها',
                  value: '${data.totalCoins}',
                ),
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    'اطلاعات روی همین دستگاه ذخیره می‌شوند.',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _recordCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF35383A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFB8A77A).withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFFB8A77A),
            size: 30,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFFF0E8D8),
                fontSize: 15,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFB8A77A),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
