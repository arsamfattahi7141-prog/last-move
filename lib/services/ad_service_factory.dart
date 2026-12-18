
import 'ad_config_store.dart';
import 'ad_provider.dart';
import 'ad_service.dart';

class AdServiceFactory {
  final AdConfigStore configStore;

  const AdServiceFactory({
    this.configStore = const AdConfigStore(),
  });

  Future<AdService> create() async {
    final config = await configStore.load();

    final service = AdService(
      config: config,
      provider: DisabledAdProvider(),
    );

    await service.initialize();

    return service;
  }
}
