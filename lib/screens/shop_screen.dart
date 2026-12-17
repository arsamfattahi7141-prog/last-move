
import 'package:flutter/material.dart';

import '../game/game_save_data.dart';
import '../game/skin_catalog.dart';
import '../services/save_service.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final SaveService _saveService = SaveService();

  GameSaveData _data = const GameSaveData();
  bool _loading = true;
  bool _busy = false;

  static const Color background = Color(0xFF292B2C);
  static const Color panel = Color(0xFF35383A);
  static const Color accent = Color(0xFFB8A77A);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _saveService.load();

    if (!mounted) return;

    setState(() {
      _data = data;
      _loading = false;
    });
  }

  bool _ownsSkin(String id) {
    return _data.ownedSkins.contains(id);
  }

  Future<void> _buyOrSelectSkin(SkinData skin) async {
    if (_busy) return;

    if (_ownsSkin(skin.id)) {
      await _updateSave(
        _data.copyWith(
          selectedSkinId: skin.id,
        ),
        'اسکین ${skin.name} انتخاب شد.',
      );
      return;
    }

    if (_data.totalCoins < skin.price) {
      _showMessage('سکه کافی نداری.');
      return;
    }

    final newOwnedSkins = [
      ..._data.ownedSkins,
      skin.id,
    ];

    await _updateSave(
      _data.copyWith(
        totalCoins: _data.totalCoins - skin.price,
        ownedSkins: newOwnedSkins,
        unlockedSkins: newOwnedSkins.length - 1,
        selectedSkinId: skin.id,
      ),
      'اسکین ${skin.name} خریداری شد.',
    );
  }

  Future<void> _updateSave(
    GameSaveData newData,
    String message,
  ) async {
    setState(() {
      _busy = true;
    });

    try {
      final success = await _saveService.save(newData);

      if (!mounted) return;

      if (success) {
        setState(() {
          _data = newData;
        });
        _showMessage(message);
      } else {
        _showMessage('ذخیره اطلاعات ناموفق بود.');
      }
    } catch (_) {
      if (mounted) {
        _showMessage('خطا در ذخیره اطلاعات.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: panel,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('فروشگاه اسکین‌ها'),
        backgroundColor: background,
        foregroundColor: const Color(0xFFF0E8D8),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: accent),
            )
          : Column(
              children: [
                _buildWallet(),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: SkinCatalog.skins.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final skin = SkinCatalog.skins[index];
                      return _buildSkinCard(skin);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildWallet() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accent.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.monetization_on_rounded,
            color: accent,
            size: 32,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'موجودی سکه',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 15,
              ),
            ),
          ),
          Text(
            '${_data.totalCoins}',
            style: const TextStyle(
              color: accent,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkinCard(SkinData skin) {
    final owned = _ownsSkin(skin.id);
    final selected = _data.selectedSkinId == skin.id;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? accent : Colors.white12,
          width: selected ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Center(
              child: Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: skin.color,
                  boxShadow: [
                    BoxShadow(
                      color: skin.glowColor.withValues(alpha: 0.45),
                      blurRadius: 22,
                      spreadRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Text(
            skin.name,
            style: const TextStyle(
              color: Color(0xFFF0E8D8),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            owned ? 'خریداری شده' : '${skin.price} سکه',
            style: const TextStyle(
              color: accent,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _busy
                  ? null
                  : selected
                      ? null
                      : () => _buyOrSelectSkin(skin),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: background,
                disabledBackgroundColor: Colors.white12,
                disabledForegroundColor: Colors.white54,
                padding: const EdgeInsets.symmetric(vertical: 9),
              ),
              child: Text(
                selected
                    ? 'انتخاب شده'
                    : owned
                        ? 'انتخاب'
                        : 'خرید',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension on GameSaveData {
  GameSaveData copyWith({
    int? totalCoins,
    int? unlockedSkins,
    List<String>? ownedSkins,
    String? selectedSkinId,
  }) {
    return GameSaveData(
      schemaVersion: schemaVersion,
      highScore: highScore,
      totalCoins: totalCoins ?? this.totalCoins,
      gamesPlayed: gamesPlayed,
      unlockedSkins: unlockedSkins ?? this.unlockedSkins,
      ownedSkins: ownedSkins ?? this.ownedSkins,
      selectedSkinId: selectedSkinId ?? this.selectedSkinId,
      completedMissions: completedMissions,
      dailyMissionProgress: dailyMissionProgress,
      dailyMissionDate: dailyMissionDate,
      soundEnabled: soundEnabled,
      vibrationEnabled: vibrationEnabled,
      controlSensitivity: controlSensitivity,
    );
  }
}
