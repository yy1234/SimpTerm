import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/presentation/keyboard_bar.dart';

void main() {
  testWidgets('keyboard bar shows Esc key', (tester) async {
    await tester.pumpWidget(const KeyboardBar());
    expect(find.text('Esc'), findsOneWidget);
  });
}
