
import 'dart:ui';

class TrailData {
  final String id;
  final String name;
  final int price;
  final Color color;
  final Color glowColor;
  final double particleRadius;
  final double lifetime;

  const TrailData({
    required this.id,
    required this.name,
    required this.price,
    required this.color,
    required this.glowColor,
    this.particleRadius = 4,
    this.lifetime = 0.35,
  });
}

class TrailCatalog {
  static const List<TrailData> trails = [
    TrailData(
      id: 'none',
      name: 'بدون افکت',
      price: 0,
      color: Color(0x00000000),
      glowColor: Color(0x00000000),
      particleRadius: 0,
      lifetime: 0,
    ),
    TrailData(
      id: 'mint',
      name: 'رد نور نعنایی',
      price: 250,
      color: Color(0xFF55D6BE),
      glowColor: Color(0x8855D6BE),
      particleRadius: 4,
      lifetime: 0.35,
    ),
    TrailData(
      id: 'fire',
      name: 'رد آتشین',
      price: 450,
      color: Color(0xFFFF8A45),
      glowColor: Color(0x99FF5722),
      particleRadius: 5,
      lifetime: 0.4,
    ),
    TrailData(
      id: 'ice',
      name: 'رد یخی',
      price: 600,
      color: Color(0xFF71D9FF),
      glowColor: Color(0x8871D9FF),
      particleRadius: 4,
      lifetime: 0.45,
    ),
    TrailData(
      id: 'violet',
      name: 'رد بنفش',
      price: 800,
      color: Color(0xFFB58AFF),
      glowColor: Color(0x99A16BFF),
      particleRadius: 4.5,
      lifetime: 0.4,
    ),
    TrailData(
      id: 'gold',
      name: 'رد طلایی',
      price: 1100,
      color: Color(0xFFFFD166),
      glowColor: Color(0x99FFB800),
      particleRadius: 5,
      lifetime: 0.45,
    ),
  ];

  static TrailData getById(String id) {
    return trails.firstWhere(
      (trail) => trail.id == id,
      orElse: () => trails.first,
    );
  }
}
