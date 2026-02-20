import 'package:flutter_test/flutter_test.dart';
import 'package:employees_flutter_task/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Employee Manager'), findsOneWidget);
  });
}
