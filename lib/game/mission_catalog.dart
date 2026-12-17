
class MissionData {
  final String id;
  final String title;
  final String description;
  final int target;
  final int reward;

  const MissionData({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.reward,
  });
}

class MissionCatalog {
  static const List<MissionData> dailyMissions = [
    MissionData(
      id: 'play_games',
      title: 'شروع دوباره',
      description: '۳ بار بازی کن',
      target: 3,
      reward: 60,
    ),
    MissionData(
      id: 'reach_score',
      title: 'امتیازگیر',
      description: 'در یک بازی به امتیاز ۲۰ برسی',
      target: 20,
      reward: 80,
    ),
    MissionData(
      id: 'earn_points',
      title: 'تمرین مداوم',
      description: 'در مجموع ۵۰ امتیاز کسب کن',
      target: 50,
      reward: 100,
    ),
  ];
}
