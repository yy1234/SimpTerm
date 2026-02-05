import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/app.dart';

void main() {
  testWidgets('App renders root', (tester) async {
    await tester.pumpWidget(const SimpTermApp());
    expect(find.text('Hosts'), findsOneWidget);
  });
}
