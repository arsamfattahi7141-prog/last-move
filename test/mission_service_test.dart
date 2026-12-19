
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:last_move/game/game_save_data.dart';
import 'package:last_move/game/mission_catalog.dart';
import 'package:last_move/services/mission_service.dart';
import 'package:last_move/services/save_service.dart';

void main() {
  late MissionService missionService;
  late SaveService saveService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    saveService = SaveService();
    missionService = MissionService(
      saveService: saveService,
    );
  });

  group('MissionService', () {
    test('prepares daily missions with empty progress', () async {
      final data = await missionService.prepareDailyMissions();

      expect(data.dailyMissionProgress, isEmpty);
      expect(data.dailyMissionDate, isNotEmpty);
    });

    test('rewards completed play mission only once', () async {
      await missionService.recordGameResult(score: 5);
      await missionService.recordGameResult(score: 5);
      final data = await missionService.recordGameResult(score: 5);

      final mission = MissionCatalog.dailyMissions.firstWhere(
        (item) => item.id == 'play_games',
      );

      expect(data.dailyMissionProgress['play_games'], mission.target);
      expect(data.totalCoins, 15 + mission.reward);
    });

    test('rewards score mission only once', () async {
      await missionService.recordGameResult(score: 20);
      final data = await missionService.recordGameResult(score: 25);

      final mission = MissionCatalog.dailyMissions.firstWhere(
        (item) => item.id == 'reach_score',
      );

      expect(data.dailyMissionProgress['reach_score'], mission.target);
      expect(data.totalCoins, 45 + mission.reward);
    });

    test('accumulates total score mission progress', () async {
      await missionService.recordGameResult(score: 20);
      await missionService.recordGameResult(score: 15);
      final data = await missionService.recordGameResult(score: 15);

      final mission = MissionCatalog.dailyMissions.firstWhere(
        (item) => item.id == 'earn_points',
      );

      expect(data.dailyMissionProgress['earn_points'], mission.target);

      // 50 game coins + 60 play reward
      // + 80 single-score reward + 100 total-score reward.
      expect(data.totalCoins, 290);
    });

    test('updates high score without losing previous record', () async {
      await missionService.recordGameResult(score: 100);
      final data = await missionService.recordGameResult(score: 30);

      expect(data.highScore, 100);
      expect(data.gamesPlayed, 2);
    });

    test('preserves existing coins and save data', () async {
      await saveService.save(
        const GameSaveData(
          highScore: 500,
          totalCoins: 200,
          gamesPlayed: 4,
          ownedSkins: ['classic', 'gold'],
          selectedSkinId: 'gold',
        ),
      );

      final data = await missionService.recordGameResult(score: 10);

      expect(data.highScore, 500);
      expect(data.totalCoins, 210);
      expect(data.gamesPlayed, 5);
      expect(data.ownedSkins, ['classic', 'gold']);
      expect(data.selectedSkinId, 'gold');
    });

    test('does not reward incomplete missions', () async {
      final data = await missionService.recordGameResult(score: 3);

      expect(data.dailyMissionProgress['play_games'], 1);
      expect(data.dailyMissionProgress['reach_score'], 3);
      expect(data.dailyMissionProgress['earn_points'], 3);
      expect(data.totalCoins, 3);
    });

    test('resets daily progress when the date changes', () async {
      var currentDate = DateTime(2026, 12, 19);

      final service = MissionService(
        saveService: saveService,
        clock: () => currentDate,
      );

      await service.recordGameResult(score: 20);

      currentDate = DateTime(2026, 12, 20);

      final data = await service.prepareDailyMissions();

      expect(data.dailyMissionProgress, isEmpty);
      expect(data.dailyMissionDate, '2026-12-20');
      expect(data.totalCoins, 100);
      expect(data.highScore, 20);
      expect(data.gamesPlayed, 1);
      expect(data.completedMissions, 1);
    });

    test('keeps daily progress when the date has not changed', () async {
      final currentDate = DateTime(2026, 12, 19);

      final service = MissionService(
        saveService: saveService,
        clock: () => currentDate,
      );

      await service.recordGameResult(score: 10);

      final data = await service.prepareDailyMissions();

      expect(data.dailyMissionProgress['play_games'], 1);
      expect(data.dailyMissionProgress['reach_score'], 10);
      expect(data.dailyMissionProgress['earn_points'], 10);
      expect(data.dailyMissionDate, '2026-12-19');
    });

    test('handles negative scores safely', () async {
      final data = await missionService.recordGameResult(score: -10);

      expect(data.highScore, 0);
      expect(data.totalCoins, 0);
      expect(data.gamesPlayed, 1);
      expect(data.dailyMissionProgress['play_games'], 1);
      expect(data.dailyMissionProgress['reach_score'], 0);
      expect(data.dailyMissionProgress['earn_points'], 0);
    });

    test('persists mission progress between service instances', () async {
      final firstService = MissionService(
        saveService: saveService,
        clock: () => DateTime(2026, 12, 19),
      );

      await firstService.recordGameResult(score: 15);

      final secondService = MissionService(
        saveService: SaveService(),
        clock: () => DateTime(2026, 12, 19),
      );

      final data = await secondService.prepareDailyMissions();

      expect(data.dailyMissionProgress['play_games'], 1);
      expect(data.dailyMissionProgress['reach_score'], 15);
      expect(data.dailyMissionProgress['earn_points'], 15);
      expect(data.totalCoins, 15);
      expect(data.gamesPlayed, 1);
    });
  });
}
