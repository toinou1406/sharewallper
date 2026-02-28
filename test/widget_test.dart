// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:myapp/main.dart';
import 'package:myapp/screens/home_page.dart';

void main() {
  testWidgets('Shows HomePage on initial launch', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We pass null for savedSessionId to simulate a first launch.
    await tester.pumpWidget(MyApp(savedSessionId: null));

    // Verify that HomePage is shown.
    expect(find.byType(HomePage), findsOneWidget);

  });
}
