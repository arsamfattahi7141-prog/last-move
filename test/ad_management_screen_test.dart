
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:last_move/screens/ad_management_screen.dart';
import 'package:last_move/services/ad_config.dart';
import 'package:last_move/services/ad_config_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'loads the ad management screen with default settings',
    (tester) async {
      await tester.view.setPhysicalSize(const Size(1080, 1920));
      await tester.view.setDevicePixelRatio(1);

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: AdManagementScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('مدیریت تبلیغات'), findsOneWidget);

      final scrollable = find.byType(Scrollable);

      final labels = [
        'فعال‌سازی کلی تبلیغات',
        'تبلیغات بنری',
        'تبلیغات تمام‌صفحه',
        'تبلیغات جایزه‌دار',
      ];

      for (final label in labels) {
        final finder = find.text(label);

        await tester.scrollUntilVisible(
          finder,
          250,
          scrollable: scrollable,
        );

        expect(finder, findsOneWidget);
      }

      final config = await AdConfigStore().load();
      expect(config.adsEnabled, isFalse);
    },
  );

  testWidgets(
    'saves changed ad settings',
    (tester) async {
      await tester.view.setPhysicalSize(const Size(1080, 1920));
      await tester.view.setDevicePixelRatio(1);

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: AdManagementScreen(),
        ),
      );

      await tester.pumpAndSettle();

      final masterSwitch = find.text('فعال‌سازی کلی تبلیغات');

      await tester.scrollUntilVisible(
        masterSwitch,
        250,
        scrollable: find.byType(Scrollable),
      );

      await tester.tap(masterSwitch);
      await tester.pumpAndSettle();

      final saveButton = find.text('ذخیره تنظیمات');

      await tester.scrollUntilVisible(
        saveButton,
        300,
        scrollable: find.byType(Scrollable),
      );

      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      final config = await AdConfigStore().load();

      expect(config.adsEnabled, isTrue);
    },
  );

  testWidgets(
    'shows confirmation before resetting settings',
    (tester) async {
      await tester.view.setPhysicalSize(const Size(1080, 1920));
      await tester.view.setDevicePixelRatio(1);

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await AdConfigStore().save(
        const AdConfig(adsEnabled: true),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: AdManagementScreen(),
        ),
      );

      await tester.pumpAndSettle();

      final resetButton = find.text('بازنشانی تنظیمات');

      await tester.scrollUntilVisible(
        resetButton,
        300,
        scrollable: find.byType(Scrollable),
      );

      await tester.tap(resetButton);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'تمام تنظیمات تبلیغات به حالت پیش‌فرض برگردند؟',
        ),
        findsOneWidget,
      );
    },
  );
}
