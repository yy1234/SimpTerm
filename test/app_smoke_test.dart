import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/app.dart';

void main() {
  testWidgets('App wraps ProviderScope', (tester) async {
    await tester.pumpWidget(const SimpTermApp());
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}
