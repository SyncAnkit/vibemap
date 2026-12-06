import 'package:flutter_test/flutter_test.dart';
import 'package:ai_smart_travel_companion/main.dart';

void main() {
  testWidgets('VibeMap renders', (WidgetTester tester) async {
    await tester.pumpWidget(const VibeMapApp());
    expect(find.text('VibeMap'), findsOneWidget);
  });
}