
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
    missionService = MissionService();
    saveService = SaveService();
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

      expect(
        data.dailyMissionProgress['play_games'],
        mission.target,
      );
      expect(data.totalCoins, 15 + mission.reward);
    });

    test('rewards score mission only once', () async {
      await missionService.recordGameResult(score: 20);
      final data = await missionService.recordGameResult(score: 25);

      final mission = MissionCatalog.dailyMissions.firstWhere(
        (item) => item.id == 'reach_score',
      );

      expect(
        data.dailyMissionProgress['reach_score'],
        mission.target,
      );
      expect(data.totalCoins, 45 + mission.reward);
    });

    test('accumulates total score mission progress', () async {
      await missionService.recordGameResult(score: 20);
      await missionService.recordGameResult(score: 15);
      final data = await missionService.recordGameResult(score: 15);

      final mission = MissionCatalog.dailyMissions.firstWhere(
        (item) => item.id == 'earn_points',
      );

      expect(
        data.dailyMissionProgress['earn_points'],
        mission.target,
      );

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
  });
}
