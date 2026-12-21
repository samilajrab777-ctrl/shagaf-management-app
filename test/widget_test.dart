import 'package:flutter_test/flutter_test.dart';
import 'package:shagaf_management/app.dart';

void main() {
  testWidgets('Shagaf app displays welcome message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ShagafApp());

    expect(find.text('مرحباً بك في تطبيق فرقة الشغف'), findsOneWidget);
  });
}
