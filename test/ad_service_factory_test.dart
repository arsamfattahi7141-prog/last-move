
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:last_move/services/ad_config.dart';
import 'package:last_move/services/ad_config_store.dart';
import 'package:last_move/services/ad_service_factory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AdServiceFactory', () {
    test('creates service with default disabled ad config', () async {
      final factory = AdServiceFactory();

      final service = await factory.create();

      expect(service.config.adsEnabled, isFalse);
      expect(service.config.bannerEnabled, isTrue);
      expect(service.config.interstitialEnabled, isTrue);
      expect(service.config.rewardedEnabled, isTrue);
    });

    test('loads saved ad config before creating service', () async {
      final store = AdConfigStore();

      await store.save(
        const AdConfig(
          adsEnabled: true,
          bannerEnabled: false,
          rewardedCoins: 75,
        ),
      );

      final factory = AdServiceFactory(configStore: store);
      final service = await factory.create();

      expect(service.config.adsEnabled, isTrue);
      expect(service.config.bannerEnabled, isFalse);
      expect(service.config.rewardedCoins, 75);
    });
  });
}
