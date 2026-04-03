import 'package:flutter_test/flutter_test.dart';

import 'package:schoolmanager_id_scanner/app.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SchoolManagerScannerApp());

    // Verify that login screen is shown
    expect(find.text('SchoolManager ID Scanner'), findsOneWidget);
  });
}
