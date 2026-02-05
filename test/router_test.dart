import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/router/app_router.dart';

void main() {
  test('router has hosts route', () {
    final router = buildAppRouter();
    expect(router.routes.any((r) => r.name == 'hosts'), true);
  });
}
