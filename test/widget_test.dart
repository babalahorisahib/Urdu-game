import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urdu_kids_game/main.dart';

void main() {
  testWidgets('HomeScreen renders onboarding and allows creating a kid profile',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const UrduKidsGameApp());
    await tester.pumpAndSettle();

    expect(find.text('حروفِ تہجی کا کھیل ✨'), findsOneWidget);
    expect(find.text('کھیل شروع کریں 🚀'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'زین');
    await tester.tap(find.text('کھیل شروع کریں 🚀'));
    await tester.pumpAndSettle();

    expect(find.text('سلام، زین!'), findsOneWidget);
    expect(find.text('حروف پہچانو'), findsOneWidget);
    expect(find.text('لفظ ملاؤ'), findsOneWidget);
    expect(find.text('حروفِ تہجی سیکھو'), findsOneWidget);
  });
}
