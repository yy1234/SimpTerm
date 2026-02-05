import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/presentation/terminal_page.dart';

import 'test_app.dart';

void main() {
  testWidgets('terminal page shows status', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: buildTestApp(const TerminalPage())),
    );
    expect(find.textContaining('Disconnected'), findsOneWidget);
  });
}
