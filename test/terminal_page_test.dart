import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/presentation/terminal_page.dart';

void main() {
  testWidgets('terminal page renders', (tester) async {
    await tester.pumpWidget(const TerminalPage());
    expect(find.text('Terminal'), findsOneWidget);
  });
}
