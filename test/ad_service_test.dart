
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:last_move/services/ad_config.dart';
import 'package:last_move/services/ad_provider.dart';
import 'package:last_move/services/ad_service.dart';

class FakeAdProvider implements AdProvider {
  int initializeCount = 0;
  int interstitialCount = 0;
  int rewardedCount = 0;
  int disposeCount = 0;

  bool interstitialResult = true;
  bool rewardedResult = true;

  @override
  Future<void> initialize() async {
    initializeCount++;
  }

  @override
  Future<bool> showInterstitial() async {
    interstitialCount++;
    return interstitialResult;
  }

  @override
  Future<bool> showRewarded() async {
    rewardedCount++;
    return rewardedResult;
  }

  @override
  Widget? buildBanner(String placement) => null;

  @override
  Future<void> dispose() async {
    disposeCount++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AdService', () {
    test('does not initialize provider when ads are disabled', () async {
      final provider = FakeAdProvider();
      final service = AdService(
        config: const AdConfig(adsEnabled: false),
        provider: provider,
      );

      await service.initialize();

      expect(provider.initializeCount, 0);
      expect(await service.onGameCompleted(), false);
      expect(await service.watchRewardedAd(), 0);
    });

    test('initializes provider only once', () async {
      final provider = FakeAdProvider();
      final service = AdService(
        config: const AdConfig(adsEnabled: true),
        provider: provider,
      );

      await service.initialize();
      await service.initialize();

      expect(provider.initializeCount, 1);
    });

    test('shows banners only in enabled placements', () async {
      final provider = FakeAdProvider();
      final service = AdService(
        config: const AdConfig(
          adsEnabled: true,
          bannerEnabled: true,
          showBannerInMenu: true,
          showBannerInShop: false,
          showBannerInRecords: true,
        ),
        provider: provider,
      );

      await service.initialize();

      expect(service.shouldShowBanner('menu'), true);
      expect(service.shouldShowBanner('shop'), false);
      expect(service.shouldShowBanner('records'), true);
      expect(service.shouldShowBanner('unknown'), false);
    });

    test('shows interstitial after configured number of games', () async {
      final provider = FakeAdProvider();
      final service = AdService(
        config: const AdConfig(
          adsEnabled: true,
          interstitialEnabled: true,
          interstitialEveryNGames: 2,
          interstitialCooldownSeconds: 30,
        ),
        provider: provider,
      );

      await service.initialize();

      expect(await service.onGameCompleted(), false);
      expect(provider.interstitialCount, 0);

      expect(await service.onGameCompleted(), true);
      expect(provider.interstitialCount, 1);
    });

    test('keeps completed game count between service instances', () async {
      final firstProvider = FakeAdProvider();
      final firstService = AdService(
        config: const AdConfig(
          adsEnabled: true,
          interstitialEveryNGames: 3,
        ),
        provider: firstProvider,
      );

      await firstService.initialize();

      expect(await firstService.onGameCompleted(), false);
      expect(await firstService.onGameCompleted(), false);

      final secondProvider = FakeAdProvider();
      final secondService = AdService(
        config: const AdConfig(
          adsEnabled: true,
          interstitialEveryNGames: 3,
        ),
        provider: secondProvider,
      );

      await secondService.initialize();

      expect(await secondService.onGameCompleted(), true);
      expect(secondProvider.interstitialCount, 1);
    });

    test('does not show interstitial when disabled', () async {
      final provider = FakeAdProvider();
      final service = AdService(
        config: const AdConfig(
          adsEnabled: true,
          interstitialEnabled: false,
        ),
        provider: provider,
      );

      await service.initialize();

      for (var i = 0; i < 5; i++) {
        expect(await service.onGameCompleted(), false);
      }

      expect(provider.interstitialCount, 0);
    });

    test('returns reward coins after successful rewarded ad', () async {
      final provider = FakeAdProvider();
      final service = AdService(
        config: const AdConfig(
          adsEnabled: true,
          rewardedEnabled: true,
          rewardedCoins: 75,
        ),
        provider: provider,
      );

      await service.initialize();

      expect(await service.watchRewardedAd(), 75);
      expect(provider.rewardedCount, 1);
    });

    test('does not reward when rewarded ad is not completed', () async {
      final provider = FakeAdProvider()
        ..rewardedResult = false;

      final service = AdService(
        config: const AdConfig(
          adsEnabled: true,
          rewardedEnabled: true,
          rewardedCoins: 75,
        ),
        provider: provider,
      );

      await service.initialize();

      expect(await service.watchRewardedAd(), 0);
      expect(provider.rewardedCount, 1);
    });

    test('does not request rewarded ad when feature is disabled', () async {
      final provider = FakeAdProvider();
      final service = AdService(
        config: const AdConfig(
          adsEnabled: true,
          rewardedEnabled: false,
        ),
        provider: provider,
      );

      await service.initialize();

      expect(await service.watchRewardedAd(), 0);
      expect(provider.rewardedCount, 0);
    });

    test('disposes initialized provider', () async {
      final provider = FakeAdProvider();
      final service = AdService(
        config: const AdConfig(adsEnabled: true),
        provider: provider,
      );

      await service.initialize();
      await service.dispose();

      expect(provider.disposeCount, 1);
    });
  });
}
