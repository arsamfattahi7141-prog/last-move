
class GameSaveData {
  final int schemaVersion;

  // آمار بازی
  final int highScore;
  final int totalCoins;
  final int gamesPlayed;

  // اسکین‌ها
  final int unlockedSkins;
  final List<String> ownedSkins;
  final String selectedSkinId;

  // افکت‌های پشت توپ
  final List<String> ownedTrails;
  final String selectedTrailId;

  // مأموریت‌های روزانه
  final int completedMissions;
  final Map<String, int> dailyMissionProgress;
  final String dailyMissionDate;

  // تنظیمات
  final bool soundEnabled;
  final bool vibrationEnabled;
  final double controlSensitivity;

  const GameSaveData({
    this.schemaVersion = 3,
    this.highScore = 0,
    this.totalCoins = 0,
    this.gamesPlayed = 0,
    this.unlockedSkins = 0,
    this.ownedSkins = const ['classic'],
    this.selectedSkinId = 'classic',
    this.ownedTrails = const ['none'],
    this.selectedTrailId = 'none',
    this.completedMissions = 0,
    this.dailyMissionProgress = const {},
    this.dailyMissionDate = '',
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.controlSensitivity = 1.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': schemaVersion,
      'highScore': highScore,
      'totalCoins': totalCoins,
      'gamesPlayed': gamesPlayed,
      'unlockedSkins': unlockedSkins,
      'ownedSkins': ownedSkins,
      'selectedSkinId': selectedSkinId,
      'ownedTrails': ownedTrails,
      'selectedTrailId': selectedTrailId,
      'completedMissions': completedMissions,
      'dailyMissionProgress': dailyMissionProgress,
      'dailyMissionDate': dailyMissionDate,
      'soundEnabled': soundEnabled,
      'vibrationEnabled': vibrationEnabled,
      'controlSensitivity': controlSensitivity,
    };
  }

  factory GameSaveData.fromJson(Map<String, dynamic> json) {
    final rawSkins = json['ownedSkins'];
    final rawTrails = json['ownedTrails'];
    final rawProgress = json['dailyMissionProgress'];

    final skins = rawSkins is List
        ? rawSkins.whereType<String>().toList()
        : <String>['classic'];

    final trails = rawTrails is List
        ? rawTrails.whereType<String>().toList()
        : <String>['none'];

    final progress = <String, int>{};

    if (rawProgress is Map) {
      for (final entry in rawProgress.entries) {
        if (entry.key is String && entry.value is num) {
          progress[entry.key as String] =
              (entry.value as num).toInt();
        }
      }
    }

    return GameSaveData(
      schemaVersion: _readInt(json['schemaVersion'], 3),
      highScore: _readInt(json['highScore'], 0),
      totalCoins: _readInt(json['totalCoins'], 0),
      gamesPlayed: _readInt(json['gamesPlayed'], 0),
      unlockedSkins: _readInt(json['unlockedSkins'], 0),
      ownedSkins: skins.isEmpty ? const ['classic'] : skins,
      selectedSkinId: json['selectedSkinId'] is String
          ? json['selectedSkinId'] as String
          : 'classic',
      ownedTrails: trails.isEmpty ? const ['none'] : trails,
      selectedTrailId: json['selectedTrailId'] is String
          ? json['selectedTrailId'] as String
          : 'none',
      completedMissions: _readInt(
        json['completedMissions'],
        0,
      ),
      dailyMissionProgress: progress,
      dailyMissionDate: json['dailyMissionDate'] is String
          ? json['dailyMissionDate'] as String
          : '',
      soundEnabled: json['soundEnabled'] is bool
          ? json['soundEnabled'] as bool
          : true,
      vibrationEnabled: json['vibrationEnabled'] is bool
          ? json['vibrationEnabled'] as bool
          : true,
      controlSensitivity: json['controlSensitivity'] is num
          ? (json['controlSensitivity'] as num).toDouble()
          : 1.0,
    );
  }

  static int _readInt(dynamic value, int fallback) {
    if (value is num) {
      return value.toInt();
    }
    return fallback;
  }
}
