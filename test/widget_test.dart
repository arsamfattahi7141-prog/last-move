
import 'package:flutter_test/flutter_test.dart';
import 'package:last_move/main.dart';

void main() {
  testWidgets('main menu renders its primary actions', (tester) async {
    await tester.pumpWidget(const LastMoveApp());

    expect(find.text('LAST MOVE'), findsOneWidget);
    expect(find.text('شروع بازی'), findsOneWidget);
    expect(find.text('رکوردها'), findsOneWidget);
    expect(find.text('فروشگاه'), findsOneWidget);
    expect(find.text('تنظیمات'), findsOneWidget);
  });
}
