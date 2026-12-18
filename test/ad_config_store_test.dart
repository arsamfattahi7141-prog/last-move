
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:last_move/services/ad_config.dart';
import 'package:last_move/services/ad_config_store.dart';

void main() {
  late AdConfigStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = AdConfigStore();
  });

  group('AdConfigStore', () {
    test('loads default config when nothing is saved', () async {
      final config = await store.load();

      expect(config.adsEnabled, false);
      expect(config.bannerEnabled, true);
      expect(config.rewardedCoins, 50);
    });

    test('saves and loads custom config', () async {
      const config = AdConfig(
        adsEnabled: true,
        bannerEnabled: false,
        interstitialEnabled: true,
        rewardedEnabled: true,
        interstitialEveryNGames: 5,
        interstitialCooldownSeconds: 180,
        rewardedCoins: 100,
        showBannerInMenu: false,
        showBannerInShop: true,
        showBannerInRecords: true,
      );

      expect(await store.save(config), true);

      final loaded = await store.load();

      expect(loaded.adsEnabled, true);
      expect(loaded.bannerEnabled, false);
      expect(loaded.interstitialEnabled, true);
      expect(loaded.rewardedEnabled, true);
      expect(loaded.interstitialEveryNGames, 5);
      expect(loaded.interstitialCooldownSeconds, 180);
      expect(loaded.rewardedCoins, 100);
      expect(loaded.showBannerInMenu, false);
      expect(loaded.showBannerInShop, true);
      expect(loaded.showBannerInRecords, true);
    });

    test('resets saved config to defaults', () async {
      await store.save(
        const AdConfig(
          adsEnabled: true,
          rewardedCoins: 200,
        ),
      );

      expect(await store.reset(), true);

      final loaded = await store.load();

      expect(loaded.adsEnabled, false);
      expect(loaded.rewardedCoins, 50);
    });

    test('handles invalid saved data safely', () async {
      final preferences = await SharedPreferences.getInstance();

      await preferences.setString(
        'last_move_ad_config',
        'invalid-json',
      );

      final loaded = await store.load();

      expect(loaded.adsEnabled, false);
      expect(loaded.rewardedCoins, 50);
    });

    test('clamps invalid numeric values to safe limits', () async {
      final preferences = await SharedPreferences.getInstance();

      await preferences.setString(
        'last_move_ad_config',
        '{"interstitialEveryNGames":0,'
            '"interstitialCooldownSeconds":99999,'
            '"rewardedCoins":-10}',
      );

      final loaded = await store.load();

      expect(loaded.interstitialEveryNGames, 1);
      expect(loaded.interstitialCooldownSeconds, 3600);
      expect(loaded.rewardedCoins, 1);
    });
  });
}
