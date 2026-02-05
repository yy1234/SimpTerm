import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/settings/presentation/settings_page.dart';

void main() {
  testWidgets('settings shows Theme section', (tester) async {
    await tester.pumpWidget(const SettingsPage());
    expect(find.text('Theme'), findsOneWidget);
  });
}
