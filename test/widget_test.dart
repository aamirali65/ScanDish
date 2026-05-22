import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recipe/main.dart';

void main() {
  testWidgets('CookLens App initialization smoke test', (WidgetTester tester) async {
    // Build our app under ProviderScope and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: CookLensApp(),
      ),
    );

    // Verify that the App is rendered
    expect(find.byType(CookLensApp), findsOneWidget);
  });
}
