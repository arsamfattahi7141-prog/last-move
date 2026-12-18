
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'ad_config.dart';

class AdConfigStore {
  static const String _configKey = 'last_move_ad_config';

  Future<AdConfig> load() async {
    final preferences = await SharedPreferences.getInstance();
    final savedConfig = preferences.getString(_configKey);

    if (savedConfig == null) {
      return const AdConfig();
    }

    try {
      final decoded = jsonDecode(savedConfig);

      if (decoded is! Map<String, dynamic>) {
        return const AdConfig();
      }

      return AdConfig.fromJson(decoded);
    } catch (_) {
      return const AdConfig();
    }
  }

  Future<bool> save(AdConfig config) async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.setString(
      _configKey,
      jsonEncode(config.toJson()),
    );
  }

  Future<bool> reset() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.remove(_configKey);
  }
}
