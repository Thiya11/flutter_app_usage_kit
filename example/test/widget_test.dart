import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app_usage_kit_example/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AppUsageKitExampleApp());
    expect(find.byType(AppUsageKitExampleApp), findsOneWidget);
  });
}
