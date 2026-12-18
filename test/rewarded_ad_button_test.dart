
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:last_move/widgets/rewarded_ad_button.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'renders the rewarded ad button',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RewardedAdButton(
              onRewardEarned: (amount) async => true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('سکه رایگان'), findsOneWidget);
      expect(find.text('با تماشای تبلیغ جایزه بگیر'), findsOneWidget);
      expect(find.text('تماشا'), findsOneWidget);
    },
  );

  testWidgets(
    'does not grant coins when rewarded ads are unavailable',
    (tester) async {
      var rewardCallbackCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RewardedAdButton(
              onRewardEarned: (amount) async {
                rewardCallbackCalled = true;
                return true;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('تماشا'));
      await tester.pumpAndSettle();

      expect(
        find.text('تبلیغ جایزه‌دار فعلاً در دسترس نیست.'),
        findsOneWidget,
      );
      expect(rewardCallbackCalled, isFalse);
    },
  );

  testWidgets(
    'does not show a success message when no reward is earned',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RewardedAdButton(
              onRewardEarned: (amount) async => true,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('تماشا'));
      await tester.pumpAndSettle();

      expect(find.textContaining('سکه به کیف پولت اضافه شد'), findsNothing);
    },
  );
}
