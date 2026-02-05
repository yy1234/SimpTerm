import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/presentation/hosts_list_page.dart';

void main() {
  testWidgets('hosts list shows empty state', (tester) async {
    await tester.pumpWidget(const HostsListPage());
    expect(find.text('No hosts yet'), findsOneWidget);
  });
}
