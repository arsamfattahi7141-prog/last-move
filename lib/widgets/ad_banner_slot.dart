
import 'package:flutter/material.dart';

import 'distributed_ad_banner.dart';

class AdBannerSlot extends StatelessWidget {
  final String placement;

  const AdBannerSlot({
    super.key,
    required this.placement,
  });

  @override
  Widget build(BuildContext context) {
    return DistributedAdBanner(
      placement: placement,
    );
  }
}
