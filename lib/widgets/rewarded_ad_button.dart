
import 'dart:async';

import 'package:flutter/material.dart';

import '../services/ad_service.dart';
import '../services/ad_service_factory.dart';

class RewardedAdButton extends StatefulWidget {
  final Future<bool> Function(int amount) onRewardEarned;

  const RewardedAdButton({
    super.key,
    required this.onRewardEarned,
  });

  @override
  State<RewardedAdButton> createState() => _RewardedAdButtonState();
}

class _RewardedAdButtonState extends State<RewardedAdButton> {
  AdService? _adService;
  bool _loading = true;
  bool _watching = false;

  static const Color accent = Color(0xFFC5AA75);
  static const Color surface = Color(0xFF252824);
  static const Color cream = Color(0xFFF2EBDD);

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final service = await AdServiceFactory().create();

      if (!mounted) {
        await service.dispose();
        return;
      }

      setState(() {
        _adService = service;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _watchAd() async {
    final service = _adService;

    if (_watching || _loading || service == null) return;

    setState(() {
      _watching = true;
    });

    try {
      final reward = await service.watchRewardedAd();

      if (!mounted) return;

      if (reward <= 0) {
        _showMessage('تبلیغ جایزه‌دار فعلاً در دسترس نیست.');
        return;
      }

      final saved = await widget.onRewardEarned(reward);

      if (!mounted) return;

      _showMessage(
        saved
            ? '$reward سکه به کیف پولت اضافه شد.'
            : 'ذخیره سکه‌ها ناموفق بود؛ دوباره تلاش کن.',
      );
    } catch (_) {
      if (mounted) {
        _showMessage('عملیات دریافت جایزه با خطا مواجه شد.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _watching = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: surface,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    final service = _adService;
    if (service != null) {
      unawaited(service.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loading &&
        (_adService == null ||
            !_adService!.config.adsEnabled ||
            !_adService!.config.rewardedEnabled)) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(18, 12, 18, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: accent.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.play_circle_fill_rounded,
              color: accent,
              size: 27,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سکه رایگان',
                  style: TextStyle(
                    color: cream,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'با تماشای تبلیغ جایزه بگیر',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 38,
            child: ElevatedButton(
              onPressed: _loading || _watching ? null : _watchAd,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: const Color(0xFF171918),
                disabledBackgroundColor:
                    accent.withValues(alpha: 0.25),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _loading || _watching
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF171918),
                      ),
                    )
                  : const Text(
                      'تماشا',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
