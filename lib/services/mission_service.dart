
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

  Future<GameSaveData> recordGameResult({
    required int score,
  }) async {
    final data = await prepareDailyMissions();

    final safeScore = score < 0 ? 0 : score;

    final progress = Map<String, int>.from(
      data.dailyMissionProgress,
    );

    var earnedCoins = safeScore;
    var completedCount = data.completedMissions;

    for (final mission in MissionCatalog.dailyMissions) {
      final current = progress[mission.id] ?? 0;
      var updated = current;

      switch (mission.id) {
        case 'play_games':
          updated = (current + 1).clamp(0, mission.target);
          break;

        case 'reach_score':
          updated = current > safeScore
              ? current
              : safeScore.clamp(0, mission.target);
          break;

        case 'earn_points':
          updated = (current + safeScore).clamp(
            0,
            mission.target,
          );
          break;
      }

      if (updated >= mission.target &&
          current < mission.target) {
        earnedCoins += mission.reward;
        completedCount++;
      }

      progress[mission.id] = updated;
    }

    final newData = GameSaveData(
      schemaVersion: data.schemaVersion,
      highScore: safeScore > data.highScore
          ? safeScore
          : data.highScore,
      totalCoins: data.totalCoins + earnedCoins,
      gamesPlayed: data.gamesPlayed + 1,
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
}
