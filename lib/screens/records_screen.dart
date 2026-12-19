
import 'package:flutter/material.dart';

import '../game/game_save_data.dart';
import '../services/save_service.dart';
import '../widgets/ad_banner_slot.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final SaveService _saveService = SaveService();

  late Future<GameSaveData> _recordsFuture;

  static const Color background = Color(0xFF171D20);
  static const Color surface = Color(0xFF263438);
  static const Color accent = Color(0xFF55D6BE);
  static const Color orange = Color(0xFFFFB45C);
  static const Color cream = Color(0xFFE8E9DF);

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
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'رکوردهای من',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: background,
        foregroundColor: cream,
        elevation: 0,
      ),
      body: FutureBuilder<GameSaveData>(
        future: _recordsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: accent),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'خطا در خواندن اطلاعات',
                style: TextStyle(color: cream),
              ),
            );
          }

          final data = snapshot.data ?? const GameSaveData();

          return RefreshIndicator(
            color: accent,
            backgroundColor: surface,
            onRefresh: _refreshRecords,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(19, 12, 19, 28),
              children: [
                _buildHeader(),
                const SizedBox(height: 22),
                _buildBestScore(data.highScore),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _buildSmallRecord(
                        icon: Icons.sports_esports_rounded,
                        title: 'تعداد بازی‌ها',
                        value: '${data.gamesPlayed}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSmallRecord(
                        icon: Icons.monetization_on_rounded,
                        title: 'مجموع سکه‌ها',
                        value: '${data.totalCoins}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.save_outlined,
                        color: accent,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'اطلاعات بازی روی همین دستگاه ذخیره می‌شوند.',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const AdBannerSlot(placement: 'records'),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'YOUR STATISTICS',
          style: TextStyle(
            color: accent,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.5,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'عملکرد تو در بازی',
          style: TextStyle(
            color: cream,
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'رکوردها و آمار پیشرفتت را اینجا ببین.',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildBestScore(int score) {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(21),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF28534F),
            Color(0xFF263F40),
            Color(0xFF263438),
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            color: orange,
            size: 43,
          ),
          const SizedBox(height: 13),
          const Text(
            'BEST SCORE',
            style: TextStyle(
              color: accent,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.5,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '$score',
            style: const TextStyle(
              color: cream,
              fontSize: 49,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'بالاترین امتیاز ثبت‌شده',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallRecord({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 17, 13, 16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.07),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: accent,
            size: 25,
          ),
          const SizedBox(height: 15),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: cream,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
