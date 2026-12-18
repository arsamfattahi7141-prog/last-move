
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:last_move/screens/ad_management_screen.dart';
import 'package:last_move/services/ad_config_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('loads the ad management screen with default settings',
      (tester) async {
    await tester.view.setPhysicalSize(const Size(1080, 2400));
    await tester.view.setDevicePixelRatio(1);

    await tester.pumpWidget(
      const MaterialApp(
        home: AdManagementScreen(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('مدیریت تبلیغات'), findsOneWidget);
    expect(find.text('فعال‌سازی کلی تبلیغات'), findsOneWidget);
    expect(find.text('تبلیغات بنری'), findsOneWidget);
    expect(find.text('تبلیغات تمام‌صفحه'), findsOneWidget);
    expect(find.text('تبلیغات جایزه‌دار'), findsOneWidget);

    final config = await AdConfigStore().load();
    expect(config.adsEnabled, isFalse);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('saves changed ad settings', (tester) async {
    await tester.view.setPhysicalSize(const Size(1080, 2400));
    await tester.view.setDevicePixelRatio(1);

    await tester.pumpWidget(
      const MaterialApp(
        home: AdManagementScreen(),
      ),
    );

    await tester.pumpAndSettle();

    final masterSwitch = find.widgetWithText(
      SwitchListTile,
      'فعال‌سازی کلی تبلیغات',
    );

    await tester.tap(masterSwitch);
    await tester.pumpAndSettle();

    final saveButton = find.text('ذخیره تنظیمات');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final config = await AdConfigStore().load();

    expect(config.adsEnabled, isTrue);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('shows confirmation before resetting settings',
      (tester) async {
    await tester.view.setPhysicalSize(const Size(1080, 2400));
    await tester.view.setDevicePixelRatio(1);

    await AdConfigStore().save(
      const AdConfigForTestPlaceholder(),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: AdManagementScreen(),
      ),
    );

    await tester.pumpAndSettle();

    final resetButton = find.text('بازنشانی تنظیمات');
    await tester.ensureVisible(resetButton);
    await tester.pumpAndSettle();
    await tester.tap(resetButton);
    await tester.pumpAndSettle();

    expect(
      find.text('تمام تنظیمات تبلیغات به حالت پیش‌فرض برگردند؟'),
      findsOneWidget,
    );

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
