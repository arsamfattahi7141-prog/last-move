
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:last_move/widgets/ad_banner_slot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'does not render banner space when ads are disabled',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AdBannerSlot(placement: 'menu'),
                AdBannerSlot(placement: 'shop'),
                AdBannerSlot(placement: 'records'),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AdBannerSlot), findsNWidgets(3));

      for (final slot in tester.widgetList<AdBannerSlot>(
        find.byType(AdBannerSlot),
      )) {
        expect(
          tester.getSize(find.byWidget(slot)),
          const Size(0, 0),
        );
      }
    },
  );

  testWidgets(
    'keeps the surrounding screen visible without ads',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Text('Top content'),
                AdBannerSlot(placement: 'menu'),
                Text('Bottom content'),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Top content'), findsOneWidget);
      expect(find.text('Bottom content'), findsOneWidget);
    },
  );
}
