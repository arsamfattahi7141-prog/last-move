
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:last_move/game/game_save_data.dart';
import 'package:last_move/services/save_service.dart';
import 'package:last_move/services/shop_service.dart';

void main() {
  late SaveService saveService;
  late ShopService shopService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    saveService = SaveService();
    shopService = ShopService(saveService: saveService);
  });

  test('buys a skin and deducts its price', () async {
    await saveService.save(
      const GameSaveData(totalCoins: 500),
    );

    final result = await shopService.buyOrSelectSkin('gold');

    expect(result.status, ShopResultStatus.purchased);
    expect(result.succeeded, true);
    expect(result.data.totalCoins, 250);
    expect(result.data.ownedSkins, contains('gold'));
    expect(result.data.selectedSkinId, 'gold');

    final saved = await saveService.load();
    expect(saved.totalCoins, 250);
    expect(saved.ownedSkins, contains('gold'));
  });

  test('rejects purchase when coins are insufficient', () async {
    await saveService.save(
      const GameSaveData(totalCoins: 100),
    );

    final result = await shopService.buyOrSelectSkin('gold');

    expect(result.status, ShopResultStatus.insufficientCoins);
    expect(result.data.totalCoins, 100);
    expect(result.data.ownedSkins, ['classic']);
  });

  test('does not charge twice for an owned skin', () async {
    await saveService.save(
      const GameSaveData(
        totalCoins: 500,
        ownedSkins: ['classic', 'gold'],
        selectedSkinId: 'classic',
      ),
    );

    final result = await shopService.buyOrSelectSkin('gold');

    expect(result.status, ShopResultStatus.selected);
    expect(result.data.totalCoins, 500);
    expect(result.data.selectedSkinId, 'gold');
  });

  test('does not charge when selected skin is already active', () async {
    await saveService.save(
      const GameSaveData(
        totalCoins: 500,
        ownedSkins: ['classic', 'gold'],
        selectedSkinId: 'gold',
      ),
    );

    final result = await shopService.buyOrSelectSkin('gold');

    expect(result.status, ShopResultStatus.alreadySelected);
    expect(result.data.totalCoins, 500);
  });

  test('rejects unknown skin IDs', () async {
    await saveService.save(
      const GameSaveData(totalCoins: 500),
    );

    final result = await shopService.buyOrSelectSkin('unknown');

    expect(result.status, ShopResultStatus.invalidSkin);
    expect(result.data.totalCoins, 500);
  });

  test('adds coins and persists the new balance', () async {
    await saveService.save(
      const GameSaveData(totalCoins: 100),
    );

    final result = await shopService.addCoins(50);

    expect(result.succeeded, true);
    expect(result.data.totalCoins, 150);

    final saved = await saveService.load();
    expect(saved.totalCoins, 150);
  });

  test('rejects zero or negative coin rewards', () async {
    await saveService.save(
      const GameSaveData(totalCoins: 100),
    );

    final zeroResult = await shopService.addCoins(0);
    final negativeResult = await shopService.addCoins(-10);

    expect(zeroResult.status, ShopResultStatus.invalidAmount);
    expect(negativeResult.status, ShopResultStatus.invalidAmount);

    final saved = await saveService.load();
    expect(saved.totalCoins, 100);
  });

  test('does not change coins when purchasing the free classic skin', () async {
    final result = await shopService.buyOrSelectSkin('classic');

    expect(result.status, ShopResultStatus.alreadySelected);
    expect(result.data.totalCoins, 0);
    expect(result.data.ownedSkins, ['classic']);
  });

  test('preserves unrelated player data when buying a skin', () async {
    await saveService.save(
      const GameSaveData(
        highScore: 900,
        totalCoins: 500,
        gamesPlayed: 7,
        ownedSkins: ['classic'],
        completedMissions: 3,
        soundEnabled: false,
        vibrationEnabled: false,
        controlSensitivity: 1.3,
      ),
    );

    final result = await shopService.buyOrSelectSkin('gold');

    expect(result.status, ShopResultStatus.purchased);
    expect(result.data.highScore, 900);
    expect(result.data.gamesPlayed, 7);
    expect(result.data.completedMissions, 3);
    expect(result.data.soundEnabled, false);
    expect(result.data.vibrationEnabled, false);
    expect(result.data.controlSensitivity, 1.3);
  });

  test('buys a trail and deducts its price', () async {
    await saveService.save(
      const GameSaveData(totalCoins: 500),
    );

    final result = await shopService.buyOrSelectTrail('mint');

    expect(result.status, ShopResultStatus.purchased);
    expect(result.data.totalCoins, 250);
    expect(result.data.ownedTrails, contains('mint'));
    expect(result.data.selectedTrailId, 'mint');

    final saved = await saveService.load();
    expect(saved.totalCoins, 250);
    expect(saved.ownedTrails, contains('mint'));
    expect(saved.selectedTrailId, 'mint');
  });

  test('rejects trail purchase when coins are insufficient', () async {
    await saveService.save(
      const GameSaveData(totalCoins: 100),
    );

    final result = await shopService.buyOrSelectTrail('mint');

    expect(result.status, ShopResultStatus.insufficientCoins);
    expect(result.data.totalCoins, 100);
    expect(result.data.ownedTrails, ['none']);
    expect(result.data.selectedTrailId, 'none');
  });

  test('selects an owned trail without charging again', () async {
    await saveService.save(
      const GameSaveData(
        totalCoins: 500,
        ownedTrails: ['none', 'mint'],
        selectedTrailId: 'none',
      ),
    );

    final result = await shopService.buyOrSelectTrail('mint');

    expect(result.status, ShopResultStatus.selected);
    expect(result.data.totalCoins, 500);
    expect(result.data.selectedTrailId, 'mint');
  });

  test('does not charge when selected trail is already active', () async {
    await saveService.save(
      const GameSaveData(
        totalCoins: 500,
        ownedTrails: ['none', 'mint'],
        selectedTrailId: 'mint',
      ),
    );

    final result = await shopService.buyOrSelectTrail('mint');

    expect(result.status, ShopResultStatus.alreadySelected);
    expect(result.data.totalCoins, 500);
  });

  test('rejects unknown trail IDs', () async {
    await saveService.save(
      const GameSaveData(totalCoins: 500),
    );

    final result = await shopService.buyOrSelectTrail('unknown');

    expect(result.status, ShopResultStatus.invalidTrail);
    expect(result.data.totalCoins, 500);
  });

  test('preserves player data when buying a trail', () async {
    await saveService.save(
      const GameSaveData(
        highScore: 900,
        totalCoins: 500,
        gamesPlayed: 7,
        completedMissions: 3,
        soundEnabled: false,
        vibrationEnabled: false,
        controlSensitivity: 1.3,
      ),
    );

    final result = await shopService.buyOrSelectTrail('mint');

    expect(result.status, ShopResultStatus.purchased);
    expect(result.data.highScore, 900);
    expect(result.data.gamesPlayed, 7);
    expect(result.data.completedMissions, 3);
    expect(result.data.soundEnabled, false);
    expect(result.data.vibrationEnabled, false);
    expect(result.data.controlSensitivity, 1.3);
  });
}
