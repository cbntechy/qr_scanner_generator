// Basic smoke test for Quick QR app.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qr_scanner_generator/app.dart';

void main() {
  testWidgets('App renders bottom navigation', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: QuickQRApp()),
    );

    // Verify the three navigation destinations exist.
    expect(find.text('Scanner'), findsOneWidget);
    expect(find.text('Generator'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
  });
}
