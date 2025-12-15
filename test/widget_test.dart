import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pay_frontend/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MobilePayApp());
    expect(find.text('MobilePay'), findsOneWidget);
  });
}
