
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../services/ad_config.dart';
import '../services/ad_config_store.dart';
import '../services/ad_media_service.dart';

class AdManagementScreen extends StatefulWidget {
  const AdManagementScreen({super.key});

  @override
  State<AdManagementScreen> createState() => _AdManagementScreenState();
}

class _AdManagementScreenState extends State<AdManagementScreen> {
  static const Color background = Color(0xFF171D20);
  static const Color panel = Color(0xFF263438);
  static const Color accent = Color(0xFF55D6BE);
  static const Color orange = Color(0xFFFFB45C);
  static const Color cream = Color(0xFFE8E9DF);

  final AdConfigStore _store = AdConfigStore();
  final AdMediaService _mediaService = AdMediaService();

  AdConfig _config = const AdConfig();
  AdMediaAsset? _media;
  VideoPlayerController? _videoController;

  bool _loading = true;
  bool _saving = false;
  bool _mediaBusy = false;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _loadConfig() async {
    try {
      final results = await Future.wait([
        _store.load(),
        _mediaService.load(),
      ]);

      if (!mounted) return;

      final config = results[0] as AdConfig;
      final media = results[1] as AdMediaAsset?;

      setState(() {
        _config = config;
        _media = media;
        _loading = false;
      });

      if (media?.isVideo == true) {
        await _initializeVideo(media!);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage('خطا در بارگذاری اطلاعات.');
    }
  }

  Future<void> _initializeVideo(AdMediaAsset media) async {
    final oldController = _videoController;
    _videoController = null;
    await oldController?.dispose();

    final controller = VideoPlayerController.file(
      File(media.path),
    );

    try {
      await controller.initialize();
      await controller.setLooping(true);

      if (!mounted || _media?.path != media.path) {
        await controller.dispose();
        return;
      }

      setState(() => _videoController = controller);
    } catch (_) {
      await controller.dispose();
      if (mounted) {
        _showMessage('پخش پیش‌نمایش ویدیو ناموفق بود.');
      }
    }
  }

  Future<void> _pickMedia() async {
    if (_mediaBusy) return;

    setState(() => _mediaBusy = true);

    try {
      final asset = await _mediaService.pickAndSave();

      if (!mounted) return;

      if (asset == null) {
        _showMessage('انتخاب فایل لغو شد.');
        return;
      }

      // کنترلر قبلی را قبل از تغییر فایل نگه می‌داریم
      // تا بتوانیم آن را به‌درستی آزاد کنیم.
      final oldController = _videoController;
      _videoController = null;

      setState(() {
        _media = asset;
      });

      await oldController?.dispose();

      if (asset.isVideo) {
        await _initializeVideo(asset);
      }

      if (mounted) {
        _showMessage('فایل تبلیغ روی این دستگاه ذخیره شد.');
      }
    } catch (error) {
      if (mounted) {
        _showMessage('انتخاب یا ذخیره فایل ناموفق بود: $error');
      }
    } finally {
      if (mounted) setState(() => _mediaBusy = false);
    }
  }

  Future<void> _deleteMedia() async {
    if (_mediaBusy || _media == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: const Text(
          'حذف فایل تبلیغ',
          style: TextStyle(color: cream),
        ),
        content: const Text(
          'فایل تبلیغ از حافظه اختصاصی بازی حذف شود؟',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'انصراف',
              style: TextStyle(color: Colors.white60),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'حذف فایل',
              style: TextStyle(color: orange),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _mediaBusy = true);

    try {
      final oldController = _videoController;
      _videoController = null;
      await oldController?.dispose();

      final success = await _mediaService.delete();

      if (!mounted) return;

      setState(() => _media = null);

      _showMessage(
        success ? 'فایل تبلیغ حذف شد.' : 'حذف فایل ناموفق بود.',
      );
    } catch (_) {
      if (mounted) _showMessage('خطا در حذف فایل تبلیغ.');
    } finally {
      if (mounted) setState(() => _mediaBusy = false);
    }
  }

  AdConfig _copyConfig({
    bool? adsEnabled,
    bool? bannerEnabled,
    bool? interstitialEnabled,
    bool? rewardedEnabled,
    int? interstitialEveryNGames,
    int? interstitialCooldownSeconds,
    int? rewardedCoins,
    bool? showBannerInMenu,
    bool? showBannerInShop,
    bool? showBannerInRecords,
  }) {
    return AdConfig(
      adsEnabled: adsEnabled ?? _config.adsEnabled,
      bannerEnabled: bannerEnabled ?? _config.bannerEnabled,
      interstitialEnabled:
          interstitialEnabled ?? _config.interstitialEnabled,
      rewardedEnabled:
          rewardedEnabled ?? _config.rewardedEnabled,
      interstitialEveryNGames:
          interstitialEveryNGames ??
              _config.interstitialEveryNGames,
      interstitialCooldownSeconds:
          interstitialCooldownSeconds ??
              _config.interstitialCooldownSeconds,
      rewardedCoins: rewardedCoins ?? _config.rewardedCoins,
      showBannerInMenu:
          showBannerInMenu ?? _config.showBannerInMenu,
      showBannerInShop:
          showBannerInShop ?? _config.showBannerInShop,
      showBannerInRecords:
          showBannerInRecords ?? _config.showBannerInRecords,
    );
  }

  void _updateConfig(AdConfig config) {
    setState(() => _config = config);
  }

  Future<void> _saveConfig() async {
    if (_saving) return;

    setState(() => _saving = true);

    try {
      final success = await _store.save(_config);
      if (!mounted) return;

      _showMessage(
        success
            ? 'تنظیمات تبلیغات ذخیره شد.'
            : 'ذخیره تنظیمات ناموفق بود.',
      );
    } catch (_) {
      if (mounted) _showMessage('خطا در ذخیره تنظیمات.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _resetConfig() async {
    if (_saving) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: const Text(
          'بازنشانی تنظیمات',
          style: TextStyle(color: cream),
        ),
        content: const Text(
          'تمام تنظیمات تبلیغات به حالت پیش‌فرض برگردند؟',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'انصراف',
              style: TextStyle(color: Colors.white60),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'بازنشانی',
              style: TextStyle(color: orange),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final success = await _store.reset();
      if (!mounted) return;

      if (success) {
        setState(() => _config = const AdConfig());
        _showMessage('تنظیمات به حالت پیش‌فرض برگشت.');
      } else {
        _showMessage('بازنشانی انجام نشد.');
      }
    } catch (_) {
      if (mounted) _showMessage('خطا در بازنشانی تنظیمات.');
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
        backgroundColor: background,
        foregroundColor: cream,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'مدیریت تبلیغات',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: accent),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
              children: [
                _buildHeader(),
                const SizedBox(height: 22),
                _sectionTitle('فایل تبلیغ'),
                _buildMediaCard(),
                const SizedBox(height: 22),
                _sectionTitle('وضعیت تبلیغات'),
                _switchTile(
                  title: 'فعال‌سازی کلی تبلیغات',
                  subtitle: 'روشن یا خاموش کردن سیستم تبلیغات.',
                  value: _config.adsEnabled,
                  onChanged: (value) => _updateConfig(
                    _copyConfig(adsEnabled: value),
                  ),
                ),
                const SizedBox(height: 18),
                _sectionTitle('نوع تبلیغات'),
                _switchTile(
                  title: 'تبلیغات بنری',
                  subtitle: 'نمایش بنر در بخش‌های انتخاب‌شده.',
                  value: _config.bannerEnabled,
                  onChanged: (value) => _updateConfig(
                    _copyConfig(bannerEnabled: value),
                  ),
                ),
                _switchTile(
                  title: 'تبلیغات تمام‌صفحه',
                  subtitle: 'نمایش تبلیغ بین بازی‌ها.',
                  value: _config.interstitialEnabled,
                  onChanged: (value) => _updateConfig(
                    _copyConfig(interstitialEnabled: value),
                  ),
                ),
                _switchTile(
                  title: 'تبلیغات جایزه‌دار',
                  subtitle: 'بازیکن با تماشای تبلیغ سکه می‌گیرد.',
                  value: _config.rewardedEnabled,
                  onChanged: (value) => _updateConfig(
                    _copyConfig(rewardedEnabled: value),
                  ),
                ),
                const SizedBox(height: 18),
                _sectionTitle('محل نمایش بنر'),
                _switchTile(
                  title: 'منوی اصلی',
                  subtitle: 'نمایش بنر در صفحه اصلی.',
                  value: _config.showBannerInMenu,
                  onChanged: (value) => _updateConfig(
                    _copyConfig(showBannerInMenu: value),
                  ),
                ),
                _switchTile(
                  title: 'فروشگاه',
                  subtitle: 'نمایش بنر در فروشگاه اسکین‌ها.',
                  value: _config.showBannerInShop,
                  onChanged: (value) => _updateConfig(
                    _copyConfig(showBannerInShop: value),
                  ),
                ),
                _switchTile(
                  title: 'رکوردها',
                  subtitle: 'نمایش بنر در صفحه رکوردها.',
                  value: _config.showBannerInRecords,
                  onChanged: (value) => _updateConfig(
                    _copyConfig(showBannerInRecords: value),
                  ),
                ),
                const SizedBox(height: 18),
                _sectionTitle('زمان‌بندی تبلیغات'),
                _sliderCard(
                  title: 'فاصله تبلیغ تمام‌صفحه',
                  description: 'بعد از چند بازی تبلیغ نمایش داده شود؟',
                  value: _config.interstitialEveryNGames.toDouble(),
                  min: 1,
                  max: 20,
                  divisions: 19,
                  valueLabel: '${_config.interstitialEveryNGames} بازی',
                  onChanged: (value) => _updateConfig(
                    _copyConfig(
                      interstitialEveryNGames: value.round(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _sliderCard(
                  title: 'فاصله زمانی تبلیغ',
                  description: 'حداقل زمان بین دو تبلیغ تمام‌صفحه.',
                  value:
                      _config.interstitialCooldownSeconds.toDouble(),
                  min: 30,
                  max: 600,
                  divisions: 19,
                  valueLabel:
                      '${_config.interstitialCooldownSeconds} ثانیه',
                  onChanged: (value) => _updateConfig(
                    _copyConfig(
                      interstitialCooldownSeconds: value.round(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _sliderCard(
                  title: 'جایزه تماشای تبلیغ',
                  description: 'تعداد سکه‌ای که بازیکن دریافت می‌کند.',
                  value: _config.rewardedCoins.toDouble(),
                  min: 10,
                  max: 500,
                  divisions: 49,
                  valueLabel: '${_config.rewardedCoins} سکه',
                  onChanged: (value) => _updateConfig(
                    _copyConfig(rewardedCoins: value.round()),
                  ),
                ),
                const SizedBox(height: 22),
                _buildSaveButton(),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _saving ? null : _resetConfig,
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('بازنشانی تنظیمات'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cream,
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 18),
                _buildNotice(),
              ],
            ),
    );
  }

  Widget _buildMediaCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accent.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_media == null) ...[
            const Icon(
              Icons.perm_media_rounded,
              color: accent,
              size: 45,
            ),
            const SizedBox(height: 10),
            const Text(
              'هنوز فایلی انتخاب نشده است',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cream,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'می‌توانی یک عکس یا ویدیو از گالری انتخاب کنی.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 11,
              ),
            ),
          ] else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: _media!.isImage
                    ? Image.file(
                        File(_media!.path),
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(
                          child: Icon(
                            Icons.broken_image_rounded,
                            color: orange,
                            size: 40,
                          ),
                        ),
                      )
                    : _buildVideoPreview(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  _media!.isVideo
                      ? Icons.video_file_rounded
                      : Icons.image_rounded,
                  color: accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _media!.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: cream,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _mediaBusy ? null : _pickMedia,
            icon: _mediaBusy
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: background,
                    ),
                  )
                : const Icon(Icons.photo_library_rounded),
            label: Text(
              _mediaBusy
                  ? 'لطفاً صبر کن...'
                  : _media == null
                      ? 'انتخاب عکس یا ویدیو'
                      : 'تغییر فایل تبلیغ',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: background,
            ),
          ),
          if (_media != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _mediaBusy ? null : _deleteMedia,
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('حذف فایل انتخاب‌شده'),
              style: OutlinedButton.styleFrom(
                foregroundColor: orange,
                side: const BorderSide(color: orange),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVideoPreview() {
    final controller = _videoController;

    if (controller == null || !controller.value.isInitialized) {
      return const ColoredBox(
        color: Colors.black26,
        child: Center(
          child: CircularProgressIndicator(color: accent),
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        VideoPlayer(controller),
        IconButton.filled(
          onPressed: () {
            setState(() {
              if (controller.value.isPlaying) {
                controller.pause();
              } else {
                controller.play();
              }
            });
          },
          icon: Icon(
            controller.value.isPlaying
                ? Icons.pause_rounded
                : Icons.play_arrow_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF28534F),
            panel,
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.3),
        ),
      ),
      child: const Row(
        children: [
          Icon(Icons.campaign_rounded, color: accent, size: 38),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AD CONTROL CENTER',
                  style: TextStyle(
                    color: accent,
                    fontSize: 10,
                    letterSpacing: 1.8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'مرکز کنترل تبلیغات بازی',
                  style: TextStyle(
                    color: cream,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'مدیریت فایل، محل و زمان نمایش تبلیغات',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: accent,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _switchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: panel,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 5,
            ),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: accent,
              activeTrackColor: accent.withValues(alpha: 0.35),
              title: Text(
                title,
                style: const TextStyle(
                  color: cream,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                  ),
                ),
              ),
              value: value,
              onChanged: _saving ? null : onChanged,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sliderCard({
    required String title,
    required String description,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String valueLabel,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 10),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.07),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: cream,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                valueLabel,
                style: const TextStyle(
                  color: orange,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
            ),
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            activeColor: accent,
            inactiveColor: Colors.white12,
            onChanged: _saving ? null : onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _saving ? null : _saveConfig,
        icon: _saving
            ? const SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: background,
                ),
              )
            : const Icon(Icons.save_rounded),
        label: Text(
          _saving ? 'در حال ذخیره...' : 'ذخیره تنظیمات',
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: background,
          disabledBackgroundColor:
              accent.withValues(alpha: 0.4),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: orange.withValues(alpha: 0.25),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: orange,
            size: 19,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'فایل و تنظیمات فعلاً فقط روی همین دستگاه ذخیره می‌شوند. '
              'برای انتشار تبلیغ برای همه بازیکنان، باید سرویس آنلاین '
              'امن و مشترک به بازی متصل شود.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
