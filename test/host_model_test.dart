import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/data/models/host.dart';

void main() {
  test('Host requires hostname', () {
    final host = Host()..hostname = '1.2.3.4';
    expect(host.hostname, '1.2.3.4');
  });
}
