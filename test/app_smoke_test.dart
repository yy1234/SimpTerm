import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/app.dart';
import 'package:simptem/core/di/settings_providers.dart';

void main() {
  testWidgets('App wraps ProviderScope', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      SimpTermApp(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      ),
    );
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}
