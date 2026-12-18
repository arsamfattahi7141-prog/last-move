import 'dart:async';

import 'package:flutter/material.dart';

import '../services/ad_service.dart';
import '../services/ad_service_factory.dart';

class AdBannerSlot extends StatefulWidget {
  final String placement;

  const AdBannerSlot({
    super.key,
    required this.placement,
  });

  @override
  State<AdBannerSlot> createState() => _AdBannerSlotState();
}

class _AdBannerSlotState extends State<AdBannerSlot> {
  AdService? _adService;
  Widget? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  Future<void> _loadBanner() async {
    AdService? service;

    try {
      service = await AdServiceFactory().create();

      final banner = service.buildBanner(widget.placement);

      if (!mounted) {
        await service.dispose();
        return;
      }

      _adService = service;

      setState(() {
        _banner = banner;
        _loaded = true;
      });
    } catch (_) {
      if (service != null) {
        await service.dispose();
      }

      if (mounted) {
        setState(() {
          _loaded = true;
          _banner = null;
        });
      }
    }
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
    if (!_loaded || _banner == null) {
      return const SizedBox.shrink();
    }

    return _banner!;
  }
}
