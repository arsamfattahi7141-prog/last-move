
import 'package:flutter/material.dart';

import '../game/game_save_data.dart';
import '../game/mission_catalog.dart';
import '../services/mission_service.dart';

class MissionsScreen extends StatefulWidget {
  const MissionsScreen({super.key});

  @override
  State<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<MissionsScreen> {
  final MissionService _missionService = MissionService();

  late Future<GameSaveData> _dataFuture;

  static const Color background = Color(0xFF292B2C);
  static const Color panel = Color(0xFF35383A);
  static const Color accent = Color(0xFFB8A77A);

  @override
  void initState() {
    super.initState();
    _loadMissions();
  }

  void _loadMissions() {
    _dataFuture = _missionService.prepareDailyMissions();
  }

  Future<void> _refresh() async {
    setState(_loadMissions);
    await _dataFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('مأموریت‌های روزانه'),
        backgroundColor: background,
        foregroundColor: const Color(0xFFF0E8D8),
      ),
      body: FutureBuilder<GameSaveData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: accent),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'خطا در دریافت مأموریت‌ها',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final data = snapshot.data ?? const GameSaveData();

          return RefreshIndicator(
            color: accent,
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _buildWallet(data.totalCoins),
                const SizedBox(height: 22),
                const Text(
                  'مأموریت‌های امروز',
                  style: TextStyle(
                    color: Color(0xFFF0E8D8),
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                for (final mission in MissionCatalog.dailyMissions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _buildMissionCard(
                      mission,
                      data.dailyMissionProgress[mission.id] ?? 0,
                    ),
                  ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'مأموریت‌ها هر روز تازه می‌شوند.',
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

  Widget _buildWallet(int coins) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accent.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.monetization_on_rounded,
            color: accent,
            size: 32,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'موجودی سکه',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 15,
              ),
            ),
          ),
          Text(
            '$coins',
            style: const TextStyle(
              color: accent,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionCard(
    MissionData mission,
    int progress,
  ) {
    final current = progress.clamp(0, mission.target);
    final completed = current >= mission.target;
    final percentage = current / mission.target;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: completed ? accent : Colors.white12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  mission.title,
                  style: const TextStyle(
                    color: Color(0xFFF0E8D8),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (completed)
                const Icon(
                  Icons.check_circle_rounded,
                  color: accent,
                  size: 23,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            mission.description,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 9,
              backgroundColor: Colors.white12,
              color: accent,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '$current / ${mission.target}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.monetization_on_rounded,
                color: accent,
                size: 18,
              ),
              const SizedBox(width: 5),
              Text(
                completed
                    ? 'دریافت شد'
                    : '+${mission.reward} سکه',
                style: const TextStyle(
                  color: accent,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
