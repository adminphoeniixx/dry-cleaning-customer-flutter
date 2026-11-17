import 'package:flutter_test/flutter_test.dart';
import 'package:dryclean_customer_app/app.dart';

void main() {
  testWidgets('login renders', (tester) async {
    await tester.pumpWidget(const LaundryApp());
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
  });
}
