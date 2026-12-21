
import 'package:flutter_test/flutter_test.dart';
import 'package:last_move/game/game_save_data.dart';

void main() {
  group('GameSaveData', () {
    test('creates default data correctly', () {
      const data = GameSaveData();

      expect(data.highScore, 0);
      expect(data.totalCoins, 0);
      expect(data.gamesPlayed, 0);
      expect(data.ownedSkins, ['classic']);
      expect(data.selectedSkinId, 'classic');
      expect(data.ownedTrails, ['none']);
      expect(data.selectedTrailId, 'none');
      expect(data.soundEnabled, true);
      expect(data.vibrationEnabled, true);
      expect(data.controlSensitivity, 1.0);
    });

    test('converts all data to JSON and back', () {
      const original = GameSaveData(
        highScore: 2500,
        totalCoins: 700,
        gamesPlayed: 15,
        unlockedSkins: 3,
        ownedSkins: ['classic', 'gold', 'shadow'],
        selectedSkinId: 'gold',
        ownedTrails: ['none', 'mint', 'fire'],
        selectedTrailId: 'fire',
        completedMissions: 8,
        dailyMissionProgress: {
          'score': 12,
          'games': 3,
        },
        dailyMissionDate: '2026-12-17',
        soundEnabled: false,
        vibrationEnabled: true,
        controlSensitivity: 1.4,
      );

      final restored = GameSaveData.fromJson(
        original.toJson(),
      );

      expect(restored.highScore, original.highScore);
      expect(restored.totalCoins, original.totalCoins);
      expect(restored.gamesPlayed, original.gamesPlayed);
      expect(restored.unlockedSkins, original.unlockedSkins);
      expect(restored.ownedSkins, original.ownedSkins);
      expect(restored.selectedSkinId, original.selectedSkinId);
      expect(restored.ownedTrails, original.ownedTrails);
      expect(restored.selectedTrailId, original.selectedTrailId);
      expect(
        restored.completedMissions,
        original.completedMissions,
      );
      expect(
        restored.dailyMissionProgress,
        original.dailyMissionProgress,
      );
      expect(
        restored.dailyMissionDate,
        original.dailyMissionDate,
      );
      expect(restored.soundEnabled, original.soundEnabled);
      expect(
        restored.vibrationEnabled,
        original.vibrationEnabled,
      );
      expect(
        restored.controlSensitivity,
        original.controlSensitivity,
      );
    });

    test('supports old saved data without trail fields', () {
      final oldData = GameSaveData.fromJson({
        'highScore': 1200,
        'totalCoins': 300,
        'gamesPlayed': 5,
        'unlockedSkins': 2,
        'completedMissions': 1,
      });

      expect(oldData.highScore, 1200);
      expect(oldData.totalCoins, 300);
      expect(oldData.gamesPlayed, 5);
      expect(oldData.unlockedSkins, 2);
      expect(oldData.completedMissions, 1);

      expect(oldData.ownedSkins, ['classic']);
      expect(oldData.selectedSkinId, 'classic');
      expect(oldData.ownedTrails, ['none']);
      expect(oldData.selectedTrailId, 'none');
      expect(oldData.soundEnabled, true);
      expect(oldData.vibrationEnabled, true);
    });

    test('uses safe defaults for invalid values', () {
      final data = GameSaveData.fromJson({
        'highScore': 'invalid',
        'totalCoins': null,
        'ownedSkins': 'invalid',
        'ownedTrails': 'invalid',
        'selectedTrailId': 123,
        'dailyMissionProgress': 'invalid',
        'soundEnabled': 'invalid',
        'controlSensitivity': 'invalid',
      });

      expect(data.highScore, 0);
      expect(data.totalCoins, 0);
      expect(data.ownedSkins, ['classic']);
      expect(data.ownedTrails, ['none']);
      expect(data.selectedTrailId, 'none');
      expect(data.dailyMissionProgress, isEmpty);
      expect(data.soundEnabled, true);
      expect(data.controlSensitivity, 1.0);
    });
  });
}
