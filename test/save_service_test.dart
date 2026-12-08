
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
  });

  test('saves and loads game data', () async {
    const data = GameSaveData(
      highScore: 1500,
      totalCoins: 250,
      gamesPlayed: 12,
      unlockedSkins: 3,
      completedMissions: 5,
    );

    await saveService.save(data);

    final loadedData = await saveService.load();

    expect(loadedData.highScore, 1500);
    expect(loadedData.totalCoins, 250);
    expect(loadedData.gamesPlayed, 12);
    expect(loadedData.unlockedSkins, 3);
    expect(loadedData.completedMissions, 5);
  });

  test('clears saved data', () async {
    await saveService.save(
      const GameSaveData(highScore: 100),
    );

    await saveService.clear();

    final data = await saveService.load();

    expect(data.highScore, 0);
  });
}
