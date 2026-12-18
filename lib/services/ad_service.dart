
import 'package:flutter/widgets.dart';

import 'ad_config.dart';
import 'ad_provider.dart';

class AdService {
  final AdConfig config;
  final AdProvider provider;

  int _completedGames = 0;
  DateTime? _lastInterstitialTime;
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

  /// بررسی نمایش تبلیغ بنری در محل موردنظر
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

  /// ساخت بنر در صورت فعال بودن تنظیمات
  Widget? buildBanner(String placement) {
    if (!shouldShowBanner(placement)) {
      return null;
    }

    return provider.buildBanner(placement);
  }

  /// بررسی تبلیغ تمام‌صفحه پس از پایان بازی
  Future<bool> onGameCompleted() async {
    if (!_initialized || !config.adsEnabled) {
      return false;
    }

    _completedGames++;

    if (!config.interstitialEnabled) {
      return false;
    }

    if (_completedGames % config.interstitialEveryNGames != 0) {
      return false;
    }

    final now = DateTime.now();
    final lastTime = _lastInterstitialTime;

    if (lastTime != null) {
      final elapsed = now.difference(lastTime).inSeconds;

      if (elapsed < config.interstitialCooldownSeconds) {
        return false;
      }
    }

    final shown = await provider.showInterstitial();

    if (shown) {
      _lastInterstitialTime = now;
    }

    return shown;
  }

  /// نمایش تبلیغ جایزه‌دار و برگرداندن مقدار سکه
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
