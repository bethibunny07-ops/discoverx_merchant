
import 'package:flutter_test/flutter_test.dart';
import 'package:discoverx_merchant/main.dart';

void main() {
  testWidgets('DiscoverX Merchant app launches', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DiscoverXMerchantApp());

    expect(find.text('DiscoverX Merchant'), findsOneWidget);
    expect(find.text('Select Your Role'), findsOneWidget);
  });
}
