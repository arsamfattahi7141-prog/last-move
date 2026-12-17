
import 'package:flutter/foundation.dart';

import '../game/game_save_data.dart';
import '../game/mission_catalog.dart';
import 'save_service.dart';

class MissionService {
  final SaveService _saveService = SaveService();

  String _today() {
    final now = DateTime.now();
    final year = now.year.toString().padLeft(4, '0');
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  Future<GameSaveData> prepareDailyMissions() async {
    final data = await _saveService.load();
    final today = _today();

    if (data.dailyMissionDate == today) {
      return data;
    }

    final resetData = GameSaveData(
      schemaVersion: data.schemaVersion,
      highScore: data.highScore,
      totalCoins: data.totalCoins,
      gamesPlayed: data.gamesPlayed,
      unlockedSkins: data.unlockedSkins,
      ownedSkins: data.ownedSkins,
      selectedSkinId: data.selectedSkinId,
      completedMissions: data.completedMissions,
      dailyMissionProgress: const {},
      dailyMissionDate: today,
      soundEnabled: data.soundEnabled,
      vibrationEnabled: data.vibrationEnabled,
      controlSensitivity: data.controlSensitivity,
    );

    await _saveService.save(resetData);
    return resetData;
  }

  Future<GameSaveData> addProgress({
    required String missionId,
    required int amount,
  }) async {
    if (amount <= 0) {
      return prepareDailyMissions();
    }

    var data = await prepareDailyMissions();

    final mission = MissionCatalog.dailyMissions.where(
      (item) => item.id == missionId,
    );

    if (mission.isEmpty) return data;

    final target = mission.first.target;
    final progress = Map<String, int>.from(
      data.dailyMissionProgress,
    );

    final current = progress[missionId] ?? 0;

    // مأموریت تکمیل‌شده دوباره جایزه نمی‌گیرد.
    if (current >= target) return data;

    final updated = (current + amount).clamp(0, target);
    progress[missionId] = updated;

    var earnedCoins = 0;
    var completedCount = data.completedMissions;

    if (updated >= target) {
      earnedCoins = mission.first.reward;
      completedCount++;
    }

    final newData = GameSaveData(
      schemaVersion: data.schemaVersion,
      highScore: data.highScore,
      totalCoins: data.totalCoins + earnedCoins,
      gamesPlayed: data.gamesPlayed,
      unlockedSkins: data.unlockedSkins,
      ownedSkins: data.ownedSkins,
      selectedSkinId: data.selectedSkinId,
      completedMissions: completedCount,
      dailyMissionProgress: progress,
      dailyMissionDate: data.dailyMissionDate,
      soundEnabled: data.soundEnabled,
      vibrationEnabled: data.vibrationEnabled,
      controlSensitivity: data.controlSensitivity,
    );

    await _saveService.save(newData);
    return newData;
  }

  Future<GameSaveData> addGameCompleted() {
    return addProgress(
      missionId: 'play_games',
      amount: 1,
    );
  }

  Future<GameSaveData> addScoreEarned(int score) async {
    var data = await addProgress(
      missionId: 'earn_points',
      amount: score,
    );

    final scoreMissionProgress =
        data.dailyMissionProgress['reach_score'] ?? 0;

    if (score > scoreMissionProgress) {
      data = await _saveReachScore(score);
    }

    return data;
  }

  Future<GameSaveData> _saveReachScore(int score) async {
    final data = await prepareDailyMissions();
    final mission = MissionCatalog.dailyMissions.firstWhere(
      (item) => item.id == 'reach_score',
    );

    final progress = Map<String, int>.from(
      data.dailyMissionProgress,
    );

    final updated = score.clamp(0, mission.target);
    final current = progress['reach_score'] ?? 0;

    if (current >= mission.target) return data;

    progress['reach_score'] = updated;

    final completed = updated >= mission.target;
    final newData = GameSaveData(
      schemaVersion: data.schemaVersion,
      highScore: data.highScore,
      totalCoins: data.totalCoins +
          (completed ? mission.reward : 0),
      gamesPlayed: data.gamesPlayed,
      unlockedSkins: data.unlockedSkins,
      ownedSkins: data.ownedSkins,
      selectedSkinId: data.selectedSkinId,
      completedMissions:
          data.completedMissions + (completed ? 1 : 0),
      dailyMissionProgress: progress,
      dailyMissionDate: data.dailyMissionDate,
      soundEnabled: data.soundEnabled,
      vibrationEnabled: data.vibrationEnabled,
      controlSensitivity: data.controlSensitivity,
    );

    await _saveService.save(newData);
    return newData;
  }
}
