
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ad_config.dart';
import 'ad_provider.dart';

class AdService {
  static const String _completedGamesKey =
      'last_move_ad_completed_games';
  static const String _lastInterstitialKey =
      'last_move_ad_last_interstitial';

  final AdConfig config;
  final AdProvider provider;

  bool _initialized = false;

  AdService({
    required this.config,
    required this.provider,
  });

  Future<void> initialize() async {
    if (_initialized) return;

    if (config.adsEnabled) {
      await provider.initialize();
    }

    _initialized = true;
  }

  bool shouldShowBanner(String placement) {
    if (!_initialized ||
        !config.adsEnabled ||
        !config.bannerEnabled) {
      return false;
    }

    switch (placement) {
      case 'menu':
        return config.showBannerInMenu;
      case 'shop':
        return config.showBannerInShop;
      case 'records':
        return config.showBannerInRecords;
      default:
        return false;
    }
  }

  Widget? buildBanner(String placement) {
    if (!shouldShowBanner(placement)) return null;
    return provider.buildBanner(placement);
  }

  Future<bool> onGameCompleted() async {
    if (!_initialized || !config.adsEnabled) {
      return false;
    }

    final preferences = await SharedPreferences.getInstance();

    final completedGames =
        (preferences.getInt(_completedGamesKey) ?? 0) + 1;

    await preferences.setInt(
      _completedGamesKey,
      completedGames,
    );

    if (!config.interstitialEnabled ||
        completedGames % config.interstitialEveryNGames != 0) {
      return false;
    }

    final lastTimestamp =
        preferences.getInt(_lastInterstitialKey);

    if (lastTimestamp != null) {
      final lastTime =
          DateTime.fromMillisecondsSinceEpoch(lastTimestamp);

      final elapsed = DateTime.now().difference(lastTime).inSeconds;

      if (elapsed < config.interstitialCooldownSeconds) {
        return false;
      }
    }

    final shown = await provider.showInterstitial();

    if (shown) {
      await preferences.setInt(
        _lastInterstitialKey,
        DateTime.now().millisecondsSinceEpoch,
      );
    }

    return shown;
  }

  Future<int> watchRewardedAd() async {
    if (!_initialized ||
        !config.adsEnabled ||
        !config.rewardedEnabled) {
      return 0;
    }

    final completed = await provider.showRewarded();
    return completed ? config.rewardedCoins : 0;
  }

  Future<void> dispose() async {
    if (!_initialized) return;

    await provider.dispose();
    _initialized = false;
  }
}
