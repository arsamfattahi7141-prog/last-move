class AdConfig {
  final bool adsEnabled;
  final bool bannerEnabled;
  final bool interstitialEnabled;
  final bool rewardedEnabled;

  final int interstitialEveryNGames;
  final int interstitialCooldownSeconds;
  final int rewardedCoins;

  final bool showBannerInMenu;
  final bool showBannerInShop;
  final bool showBannerInRecords;

  const AdConfig({
    this.adsEnabled = false,
    this.bannerEnabled = true,
    this.interstitialEnabled = true,
    this.rewardedEnabled = true,
    this.interstitialEveryNGames = 3,
    this.interstitialCooldownSeconds = 120,
    this.rewardedCoins = 50,
    this.showBannerInMenu = true,
    this.showBannerInShop = false,
    this.showBannerInRecords = false,
  });

  factory AdConfig.fromJson(Map<String, dynamic> json) {
    return AdConfig(
      adsEnabled: _readBool(json['adsEnabled'], false),
      bannerEnabled: _readBool(json['bannerEnabled'], true),
      interstitialEnabled:
          _readBool(json['interstitialEnabled'], true),
      rewardedEnabled:
          _readBool(json['rewardedEnabled'], true),
      interstitialEveryNGames:
          _readInt(json['interstitialEveryNGames'], 3)
              .clamp(1, 20),
      interstitialCooldownSeconds:
          _readInt(json['interstitialCooldownSeconds'], 120)
              .clamp(30, 3600),
      rewardedCoins:
          _readInt(json['rewardedCoins'], 50).clamp(1, 10000),
      showBannerInMenu:
          _readBool(json['showBannerInMenu'], true),
      showBannerInShop:
          _readBool(json['showBannerInShop'], false),
      showBannerInRecords:
          _readBool(json['showBannerInRecords'], false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'adsEnabled': adsEnabled,
      'bannerEnabled': bannerEnabled,
      'interstitialEnabled': interstitialEnabled,
      'rewardedEnabled': rewardedEnabled,
      'interstitialEveryNGames': interstitialEveryNGames,
      'interstitialCooldownSeconds':
          interstitialCooldownSeconds,
      'rewardedCoins': rewardedCoins,
      'showBannerInMenu': showBannerInMenu,
      'showBannerInShop': showBannerInShop,
      'showBannerInRecords': showBannerInRecords,
    };
  }

  static bool _readBool(dynamic value, bool fallback) {
    return value is bool ? value : fallback;
  }

  static int _readInt(dynamic value, int fallback) {
    return value is num ? value.toInt() : fallback;
  }
}
