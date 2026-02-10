import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/host_form_page.dart';

import 'test_app.dart';

void main() {
  testWidgets('host form renders required fields', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: buildTestApp(const HostFormPage())),
    );
    expect(find.text('Host / IP'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('host form renders terminal override controls', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: buildTestApp(const HostFormPage())),
    );

    expect(find.text('Terminal Theme'), findsOneWidget);
    expect(find.text('Cursor Style'), findsOneWidget);
    expect(find.text('Follow global setting'), findsAtLeastNWidgets(1));
  });
}
