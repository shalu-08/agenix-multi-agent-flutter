import 'package:flutter_test/flutter_test.dart';
import 'package:agenix_test/main.dart';

void main() {
  testWidgets('App renders', (WidgetTester tester) async {
    await tester.pumpWidget(const AgenixApp());
    expect(find.text('🤖 Astra - Agenix Chat'), findsOneWidget);
  });
}
