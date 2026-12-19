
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

  static const Color background = Color(0xFF171D20);
  static const Color surface = Color(0xFF263438);
  static const Color accent = Color(0xFF55D6BE);
  static const Color orange = Color(0xFFFFB45C);
  static const Color cream = Color(0xFFE8E9DF);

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
        title: const Text(
          'مأموریت‌های روزانه',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: background,
        foregroundColor: cream,
        elevation: 0,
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
                style: TextStyle(color: cream),
              ),
            );
          }

          final data = snapshot.data ?? const GameSaveData();

          return RefreshIndicator(
            color: accent,
            backgroundColor: surface,
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(19, 12, 19, 28),
              children: [
                _buildHeader(),
                const SizedBox(height: 18),
                _buildWallet(data.totalCoins),
                const SizedBox(height: 25),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'چالش‌های امروز',
                        style: TextStyle(
                          color: cream,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      '${MissionCatalog.dailyMissions.length} مأموریت',
                      style: const TextStyle(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (int i = 0;
                    i < MissionCatalog.dailyMissions.length;
                    i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 13),
                    child: _buildMissionCard(
                      MissionCatalog.dailyMissions[i],
                      data.dailyMissionProgress[
                              MissionCatalog.dailyMissions[i].id] ??
                          0,
                      i + 1,
                    ),
                  ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.autorenew_rounded,
                        color: orange,
                        size: 18,
                      ),
                      SizedBox(width: 9),
                      Text(
                        'مأموریت‌ها هر روز تازه می‌شوند.',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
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
          'DAILY CHALLENGES',
          style: TextStyle(
            color: accent,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.5,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'هر روز یک قدم جلوتر',
          style: TextStyle(
            color: cream,
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'چالش‌ها را کامل کن و سکه بیشتری به دست بیاور.',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildWallet(int coins) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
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
          color: accent.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.monetization_on_rounded,
              color: accent,
              size: 27,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Text(
              'موجودی سکه',
              style: TextStyle(
                color: cream,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          Text(
            '$coins',
            style: const TextStyle(
              color: accent,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionCard(
    MissionData mission,
    int progress,
    int number,
  ) {
    final current = progress.clamp(0, mission.target);
    final completed = current >= mission.target;
    final percentage = current / mission.target;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: completed
              ? accent.withValues(alpha: 0.65)
              : Colors.white.withValues(alpha: 0.07),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 37,
                height: 37,
                decoration: BoxDecoration(
                  color: (completed ? accent : orange)
                      .withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Center(
                  child: Text(
                    number.toString().padLeft(2, '0'),
                    style: TextStyle(
                      color: completed ? accent : orange,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  mission.title,
                  style: const TextStyle(
                    color: cream,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (completed)
                const Icon(
                  Icons.verified_rounded,
                  color: accent,
                  size: 22,
                ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            mission.description,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'پیشرفت',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
              Text(
                '$current / ${mission.target}',
                style: const TextStyle(
                  color: cream,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 8,
              backgroundColor: Colors.white10,
              color: completed ? accent : orange,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: orange,
                size: 19,
              ),
              const SizedBox(width: 6),
              Text(
                '+${mission.reward} سکه',
                style: const TextStyle(
                  color: orange,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                completed ? 'تکمیل شده' : 'در حال انجام',
                style: TextStyle(
                  color: completed ? accent : Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
