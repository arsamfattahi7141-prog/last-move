
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../services/ad_distribution_service.dart';

class DistributedAdBanner extends StatefulWidget {
  final String placement;

  const DistributedAdBanner({
    super.key,
    required this.placement,
  });

  @override
  State<DistributedAdBanner> createState() =>
      _DistributedAdBannerState();
}

class _DistributedAdBannerState
    extends State<DistributedAdBanner> {
  final AdDistributionService _service =
      AdDistributionService();

  List<DistributedAd> _ads = [];
  VideoPlayerController? _videoController;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAds();
  }

  Future<void> _loadAds() async {
    List<DistributedAd> ads;

    try {
      ads = await _service.sync();
    } catch (_) {
      ads = await _service.loadCachedAds();
    }

    if (!mounted) return;

    final matchingAds = ads
        .where((ad) => ad.appearsIn(widget.placement))
        .toList();

    setState(() {
      _ads = matchingAds;
      _loading = false;
    });

    if (matchingAds.isNotEmpty &&
        matchingAds.first.isVideo) {
      await _initializeVideo(matchingAds.first);
    }
  }

  Future<void> _initializeVideo(DistributedAd ad) async {
    final controller = VideoPlayerController.file(
      File(ad.localPath),
    );

    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _videoController = controller;
      });

      await controller.play();
    } catch (_) {
      await controller.dispose();
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _ads.isEmpty) {
      return const SizedBox.shrink();
    }

    final ad = _ads.first;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      height: 92,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF263438),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF55D6BE).withValues(alpha: 0.35),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (ad.isImage)
            Image.file(
              File(ad.localPath),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox.shrink();
              },
            )
          else if (ad.isVideo)
            _buildVideo(),

          Positioned(
            top: 7,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Text(
                'تبلیغات',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideo() {
    final controller = _videoController;

    if (controller == null ||
        !controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF55D6BE),
          strokeWidth: 2,
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: controller.value.size.width,
        height: controller.value.size.height,
        child: VideoPlayer(controller),
      ),
    );
  }
}
