
class GameSaveData {
  final int highScore;
  final int totalCoins;
  final int gamesPlayed;
  final int unlockedSkins;
  final int completedMissions;

  const GameSaveData({
    this.highScore = 0,
    this.totalCoins = 0,
    this.gamesPlayed = 0,
    this.unlockedSkins = 0,
    this.completedMissions = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'highScore': highScore,
      'totalCoins': totalCoins,
      'gamesPlayed': gamesPlayed,
      'unlockedSkins': unlockedSkins,
      'completedMissions': completedMissions,
    };
  }

  factory GameSaveData.fromJson(Map<String, dynamic> json) {
    return GameSaveData(
      highScore: json['highScore'] as int? ?? 0,
      totalCoins: json['totalCoins'] as int? ?? 0,
      gamesPlayed: json['gamesPlayed'] as int? ?? 0,
      unlockedSkins: json['unlockedSkins'] as int? ?? 0,
      completedMissions: json['completedMissions'] as int? ?? 0,
    );
  }
}
