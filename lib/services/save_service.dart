
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../game/game_save_data.dart';

class SaveService {
  static const String _saveKey = 'last_move_save_data';

  Future<GameSaveData> load() async {
    final preferences = await SharedPreferences.getInstance();
    final savedData = preferences.getString(_saveKey);

    if (savedData == null) {
      return const GameSaveData();
    }

    try {
      final decoded = jsonDecode(savedData) as Map<String, dynamic>;
      return GameSaveData.fromJson(decoded);
    } catch (_) {
      return const GameSaveData();
    }
  }

  Future<bool> save(GameSaveData data) async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.setString(
      _saveKey,
      jsonEncode(data.toJson()),
    );
  }

  Future<bool> clear() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.remove(_saveKey);
  }
}
