import 'package:flutter_test/flutter_test.dart';
import 'package:pizza_pete_app/main.dart';

void main() {
  testWidgets('PizzaPeteApp builds cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const PizzaPeteApp());
    await tester.pump();
    expect(find.byType(PizzaPeteApp), findsOneWidget);
  });
}