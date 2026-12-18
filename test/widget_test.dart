
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:last_move/screens/main_menu.dart';

void main() {
  testWidgets('main menu renders its primary actions', (tester) async {
    await tester.pumpWidget(
      const TestApp(),
    );

    expect(find.text('LAST MOVE'), findsNWidgets(2));
    expect(find.text('شروع بازی'), findsOneWidget);
    expect(find.text('رکوردها'), findsOneWidget);
    expect(find.text('فروشگاه'), findsOneWidget);
    expect(find.text('مأموریت‌های روزانه'), findsOneWidget);
    expect(find.text('تنظیمات'), findsOneWidget);
  });
}

class TestApp extends StatelessWidget {
  const TestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MainMenu(),
    );
  }
}
