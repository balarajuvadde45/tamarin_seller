import 'package:flutter_test/flutter_test.dart';
import 'package:tamarin_partner/main.dart';

void main() {
  testWidgets('Partner app boots to the seller entry screen', (
    tester,
  ) async {
    await tester.pumpWidget(const TamarinPartnerApp());
    expect(find.text('Tamarin Partner'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Sell on Tamarin'), findsWidgets);
    expect(find.text('Sign in to start selling').hitTestable(), findsOneWidget);
  });
}
