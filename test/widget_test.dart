import 'package:flutter_test/flutter_test.dart';
import 'package:ayaz_descon/main.dart';

void main() {
  testWidgets('App starts with Splash Screen smoke test',
      (WidgetTester tester) async {
    // 1. Build our app and trigger a frame.
    // We use DamApp() because that is what you defined in your main.dart.
    await tester.pumpWidget(const DamApp());

    // 2. Verify that the Splash Screen branding is present.
    expect(find.text('AYAZ DESCON'), findsOneWidget);
    expect(find.text('DAM CONSTRUCTION MANAGEMENT'), findsOneWidget);

    // 3. Verify that the developer signature is present.
    expect(find.text('ENGINEERED BY DANIAL MALIK'), findsOneWidget);
  });
}
