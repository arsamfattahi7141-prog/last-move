
import 'package:flutter/material.dart';

import '../game/game_save_data.dart';
import '../services/save_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SaveService _saveService = SaveService();

  static const Color background = Color(0xFF292B2C);
  static const Color panel = Color(0xFF35383A);
  static const Color accent = Color(0xFFB8A77A);

  GameSaveData _data = const GameSaveData();
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final data = await _saveService.load();

    if (!mounted) return;

    setState(() {
      _data = data;
      _isLoading = false;
    });
  }

  Future<void> _updateSettings({
    bool? soundEnabled,
    bool? vibrationEnabled,
    double? controlSensitivity,
  }) async {
    if (_isSaving) return;

    final updatedData = GameSaveData(
      schemaVersion: _data.schemaVersion,
      highScore: _data.highScore,
      totalCoins: _data.totalCoins,
      gamesPlayed: _data.gamesPlayed,
      unlockedSkins: _data.unlockedSkins,
      ownedSkins: _data.ownedSkins,
      selectedSkinId: _data.selectedSkinId,
      completedMissions: _data.completedMissions,
      dailyMissionProgress: _data.dailyMissionProgress,
      dailyMissionDate: _data.dailyMissionDate,
      soundEnabled: soundEnabled ?? _data.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? _data.vibrationEnabled,
      controlSensitivity:
          controlSensitivity ?? _data.controlSensitivity,
    );

    setState(() {
      _data = updatedData;
      _isSaving = true;
    });

    try {
      final success = await _saveService.save(updatedData);

      if (!mounted) return;

      if (!success) {
        setState(() {
          _data = _data;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ذخیره تنظیمات انجام نشد.'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا در ذخیره تنظیمات.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('تنظیمات بازی'),
        backgroundColor: background,
        foregroundColor: const Color(0xFFF0E8D8),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: accent),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _sectionTitle('عمومی'),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  icon: Icons.volume_up_rounded,
                  title: 'صدای بازی',
                  subtitle: 'فعال یا غیرفعال کردن صداها',
                  value: _data.soundEnabled,
                  onChanged: (value) {
                    _updateSettings(soundEnabled: value);
                  },
                ),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  icon: Icons.vibration_rounded,
                  title: 'لرزش',
                  subtitle: 'فعال یا غیرفعال کردن بازخورد لرزشی',
                  value: _data.vibrationEnabled,
                  onChanged: (value) {
                    _updateSettings(vibrationEnabled: value);
                  },
                ),
                const SizedBox(height: 28),
                _sectionTitle('کنترل بازی'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: panel,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.tune_rounded,
                            color: accent,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'حساسیت حرکت توپ',
                              style: TextStyle(
                                color: Color(0xFFF0E8D8),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '${(_data.controlSensitivity * 100).round()}%',
                            style: const TextStyle(
                              color: accent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'میزان واکنش توپ به حرکت انگشت',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                      Slider(
                        value: _data.controlSensitivity
                            .clamp(0.5, 2.0)
                            .toDouble(),
                        min: 0.5,
                        max: 2.0,
                        divisions: 15,
                        activeColor: accent,
                        inactiveColor: Colors.white12,
                        onChanged: _isSaving
                            ? null
                            : (value) {
                                setState(() {
                                  _data = GameSaveData(
                                    schemaVersion: _data.schemaVersion,
                                    highScore: _data.highScore,
                                    totalCoins: _data.totalCoins,
                                    gamesPlayed: _data.gamesPlayed,
                                    unlockedSkins: _data.unlockedSkins,
                                    ownedSkins: _data.ownedSkins,
                                    selectedSkinId: _data.selectedSkinId,
                                    completedMissions: _data.completedMissions,
                                    dailyMissionProgress:
                                        _data.dailyMissionProgress,
                                    dailyMissionDate: _data.dailyMissionDate,
                                    soundEnabled: _data.soundEnabled,
                                    vibrationEnabled: _data.vibrationEnabled,
                                    controlSensitivity: value,
                                  );
                                });
                              },
                        onChangeEnd: (value) {
                          _updateSettings(controlSensitivity: value);
                        },
                      ),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'کم',
                            style: TextStyle(color: Colors.white54),
                          ),
                          Text(
                            'زیاد',
                            style: TextStyle(color: Colors.white54),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (_isSaving)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(color: accent),
                    ),
                  ),
                const Center(
                  child: Text(
                    'تنظیمات به‌صورت خودکار ذخیره می‌شوند.',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: accent,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accent.withValues(alpha: 0.3),
        ),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: Icon(icon, color: accent),
        title: Text(
          title,
          style: const TextStyle(
            color: Color(0xFFF0E8D8),
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
        value: value,
        activeThumbColor: accent,
        onChanged: _isSaving ? null : onChanged,
      ),
    );
  }
}
