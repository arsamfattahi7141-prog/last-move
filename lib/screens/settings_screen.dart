
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import '../game/game_save_data.dart';
import '../services/save_service.dart';
import 'ad_management_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SaveService _saveService = SaveService();

  static const Color background = Color(0xFF171D20);
  static const Color panel = Color(0xFF263438);
  static const Color accent = Color(0xFF55D6BE);
  static const Color orange = Color(0xFFFFB45C);
  static const Color cream = Color(0xFFE8E9DF);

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

  GameSaveData _createUpdatedData({
    bool? soundEnabled,
    bool? vibrationEnabled,
    double? controlSensitivity,
  }) {
    return GameSaveData(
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
  }

  Future<void> _updateSettings({
    bool? soundEnabled,
    bool? vibrationEnabled,
    double? controlSensitivity,
  }) async {
    if (_isSaving) return;

    final previousData = _data;
    final updatedData = _createUpdatedData(
      soundEnabled: soundEnabled,
      vibrationEnabled: vibrationEnabled,
      controlSensitivity: controlSensitivity,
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
          _data = previousData;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ذخیره تنظیمات انجام نشد.'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _data = previousData;
      });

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

  void _openAdManagement() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AdManagementScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'تنظیمات بازی',
          style: TextStyle(
            color: cream,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: background,
        foregroundColor: cream,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: accent),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                _buildHeader(),
                const SizedBox(height: 28),
                _sectionTitle('عمومی', Icons.tune_rounded),
                const SizedBox(height: 14),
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
                  subtitle: 'بازخورد لرزشی هنگام برخورد',
                  value: _data.vibrationEnabled,
                  onChanged: (value) {
                    _updateSettings(vibrationEnabled: value);
                  },
                ),
                const SizedBox(height: 30),
                _sectionTitle('کنترل بازی', Icons.gamepad_rounded),
                const SizedBox(height: 14),
                _buildSensitivityCard(),
                if (kDebugMode) ...[
                  const SizedBox(height: 28),
                  _sectionTitle(
                    'ابزارهای توسعه',
                    Icons.build_circle_outlined,
                  ),
                  const SizedBox(height: 14),
                  _buildAdManagementTile(),
                ],
                const SizedBox(height: 24),
                _buildSaveStatus(),
                const SizedBox(height: 30),
                _buildFooter(),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF28534F),
            panel,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: accent.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.settings_rounded,
              color: accent,
              size: 29,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GAME PREFERENCES',
                  style: TextStyle(
                    color: accent,
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'تجربه بازی خودت رو تنظیم کن',
                  style: TextStyle(
                    color: cream,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: accent, size: 21),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: cream,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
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
        horizontal: 15,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: accent),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: cream,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
            ),
          ),
        ),
        value: value,
        activeThumbColor: accent,
        activeTrackColor: accent.withValues(alpha: 0.35),
        onChanged: _isSaving ? null : onChanged,
      ),
    );
  }

  Widget _buildSensitivityCard() {
    final sensitivity =
        _data.controlSensitivity.clamp(0.5, 2.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accent.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.swap_horiz_rounded,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'حساسیت حرکت توپ',
                  style: TextStyle(
                    color: cream,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${(sensitivity * 100).round()}%',
                style: const TextStyle(
                  color: accent,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'میزان واکنش توپ به حرکت انگشت را تنظیم کن.',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Slider(
            value: sensitivity,
            min: 0.5,
            max: 2.0,
            divisions: 15,
            activeColor: accent,
            inactiveColor: Colors.white12,
            onChanged: _isSaving
                ? null
                : (value) {
                    setState(() {
                      _data = _createUpdatedData(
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
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
              Text(
                'زیاد',
                style: TextStyle(
                  color: orange,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdManagementTile() {
    return Material(
      color: panel,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: _openAdManagement,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: accent.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: orange.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.campaign_rounded,
                  color: orange,
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'پنل مدیریت تبلیغات',
                      style: TextStyle(
                        color: cream,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'تنظیم محل و زمان نمایش تبلیغات',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: accent,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSaveStatus() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_isSaving)
            const SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: accent,
              ),
            )
          else
            const Icon(
              Icons.save_rounded,
              color: accent,
              size: 18,
            ),
          const SizedBox(width: 9),
          Text(
            _isSaving
                ? 'در حال ذخیره تنظیمات...'
                : 'تنظیمات به‌صورت خودکار ذخیره می‌شوند.',
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return const Column(
      children: [
        Text(
          'LAST MOVE',
          style: TextStyle(
            color: cream,
            fontSize: 13,
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 7),
        Text(
          'POWERED BY aVaJ.LaB',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 9,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}
