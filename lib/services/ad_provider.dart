
import 'package:flutter/widgets.dart';

abstract class AdProvider {
  /// آماده‌سازی سرویس تبلیغات
  Future<void> initialize();

  /// نمایش تبلیغ تمام‌صفحه
  /// true یعنی تبلیغ با موفقیت نمایش داده شد.
  Future<bool> showInterstitial();

  /// نمایش تبلیغ جایزه‌دار
  /// true یعنی کاربر تبلیغ را کامل دیده و پاداش گرفته است.
  Future<bool> showRewarded();

  /// ساخت ویجت تبلیغ بنری برای محل موردنظر.
  /// پیاده‌سازی سرویس واقعی این متد را بازنویسی می‌کند.
  Widget? buildBanner(String placement) {
    return null;
  }

  /// آزادسازی منابع سرویس
  Future<void> dispose();
}

/// پیاده‌سازی موقت برای زمان توسعه و تست.
/// تا اتصال سرویس واقعی، هیچ تبلیغی نمایش داده نمی‌شود.
class DisabledAdProvider implements AdProvider {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> showInterstitial() async {
    return false;
  }

  @override
  Future<bool> showRewarded() async {
    return false;
  }

  @override
  Widget? buildBanner(String placement) {
    return null;
  }

  @override
  Future<void> dispose() async {}
}

