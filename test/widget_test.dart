import 'package:flutter_test/flutter_test.dart';
import 'package:shagaf_management/app.dart';

void main() {
  testWidgets('Shagaf home screen shows Arabic navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ShagafApp());

    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('الكشوفات'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('فرقة الشغف'), findsOneWidget);
  });

  testWidgets('bottom navigation switches page titles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ShagafApp());

    await tester.tap(find.text('الكشوفات'));
    await tester.pump();
    expect(find.text('الكشوفات'), findsWidgets);

    await tester.tap(find.text('الإعدادات').last);
    await tester.pump();
    expect(find.text('الإعدادات'), findsWidgets);
  });
}
