
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:last_move/game/game_save_data.dart';
import 'package:last_move/services/save_service.dart';

void main() {
  late SaveService saveService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    saveService = SaveService();
  });

  test('loads default data when no save exists', () async {
    final data = await saveService.load();

    expect(data.highScore, 0);
    expect(data.totalCoins, 0);
    expect(data.gamesPlayed, 0);
    expect(data.ownedSkins, ['classic']);
    expect(data.selectedSkinId, 'classic');
    expect(data.soundEnabled, true);
    expect(data.vibrationEnabled, true);
    expect(data.controlSensitivity, 1.0);
  });

  test('saves and restores all player data', () async {
    const data = GameSaveData(
      schemaVersion: 2,
      highScore: 1500,
      totalCoins: 250,
      gamesPlayed: 12,
      unlockedSkins: 3,
      ownedSkins: ['classic', 'gold', 'silver'],
      selectedSkinId: 'gold',
      completedMissions: 5,
      dailyMissionProgress: {
        'play_games': 2,
        'reach_score': 80,
        'earn_points': 150,
      },
      dailyMissionDate: '2026-12-18',
      soundEnabled: false,
      vibrationEnabled: true,
      controlSensitivity: 1.4,
    );

    final saved = await saveService.save(data);
    expect(saved, true);

    final loaded = await saveService.load();

    expect(loaded.schemaVersion, 2);
    expect(loaded.highScore, 1500);
    expect(loaded.totalCoins, 250);
    expect(loaded.gamesPlayed, 12);
    expect(loaded.unlockedSkins, 3);
    expect(loaded.ownedSkins, ['classic', 'gold', 'silver']);
    expect(loaded.selectedSkinId, 'gold');
    expect(loaded.completedMissions, 5);
    expect(loaded.dailyMissionProgress, {
      'play_games': 2,
      'reach_score': 80,
      'earn_points': 150,
    });
    expect(loaded.dailyMissionDate, '2026-12-18');
    expect(loaded.soundEnabled, false);
    expect(loaded.vibrationEnabled, true);
    expect(loaded.controlSensitivity, 1.4);
  });

  test('preserves existing data when saving updated data', () async {
    await saveService.save(
      const GameSaveData(
        highScore: 500,
        totalCoins: 100,
        ownedSkins: ['classic', 'gold'],
        selectedSkinId: 'gold',
      ),
    );

    await saveService.save(
      const GameSaveData(
        highScore: 700,
        totalCoins: 180,
        ownedSkins: ['classic', 'gold'],
        selectedSkinId: 'gold',
      ),
    );

    final loaded = await saveService.load();

    expect(loaded.highScore, 700);
    expect(loaded.totalCoins, 180);
    expect(loaded.ownedSkins, ['classic', 'gold']);
    expect(loaded.selectedSkinId, 'gold');
  });

  test('returns default data when saved JSON is invalid', () async {
    SharedPreferences.setMockInitialValues({
      'last_move_save_data': '{invalid-json',
    });

    final data = await saveService.load();

    expect(data.highScore, 0);
    expect(data.totalCoins, 0);
    expect(data.ownedSkins, ['classic']);
  });

  test('clears saved data', () async {
    await saveService.save(
      const GameSaveData(
        highScore: 100,
        totalCoins: 50,
      ),
    );

    final cleared = await saveService.clear();
    expect(cleared, true);

    final data = await saveService.load();

    expect(data.highScore, 0);
    expect(data.totalCoins, 0);
  });
}
