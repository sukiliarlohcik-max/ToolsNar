import 'package:flutter_test/flutter_test.dart';
import 'package:toolsnar/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ToolsNarApp());
    await tester.pump();
    expect(find.byType(ToolsNarApp), findsOneWidget);
  });
}
