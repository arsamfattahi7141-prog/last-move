
import 'package:flutter/material.dart';

class SkinData {
  final String id;
  final String name;
  final int price;
  final Color color;
  final Color glowColor;

  const SkinData({
    required this.id,
    required this.name,
    required this.price,
    required this.color,
    required this.glowColor,
  });
}

class SkinCatalog {
  static const List<SkinData> skins = [
    SkinData(
      id: 'classic',
      name: 'کلاسیک',
      price: 0,
      color: Color(0xFFF0E8D8),
      glowColor: Color(0xFFB8A77A),
    ),
    SkinData(
      id: 'gold',
      name: 'طلایی',
      price: 250,
      color: Color(0xFFFFD54F),
      glowColor: Color(0xFFFFA000),
    ),
    SkinData(
      id: 'ruby',
      name: 'یاقوتی',
      price: 500,
      color: Color(0xFFE53935),
      glowColor: Color(0xFFFF5252),
    ),
    SkinData(
      id: 'ocean',
      name: 'اقیانوسی',
      price: 750,
      color: Color(0xFF29B6F6),
      glowColor: Color(0xFF0288D1),
    ),
    SkinData(
      id: 'emerald',
      name: 'زمردی',
      price: 1000,
      color: Color(0xFF66BB6A),
      glowColor: Color(0xFF2E7D32),
    ),
    SkinData(
      id: 'shadow',
      name: 'سایه',
      price: 1500,
      color: Color(0xFF616161),
      glowColor: Color(0xFF212121),
    ),
  ];

  static SkinData getById(String id) {
    return skins.firstWhere(
      (skin) => skin.id == id,
      orElse: () => skins.first,
    );
  }
}
