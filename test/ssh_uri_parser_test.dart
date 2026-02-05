import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/hosts/application/ssh_uri_parser.dart';

void main() {
  test('parses ssh user@host', () {
    final result = parseSshTarget('ssh root@192.168.0.10');
    expect(result?.user, 'root');
    expect(result?.host, '192.168.0.10');
  });

  test('parses ssh -p 2222 user@host', () {
    final result = parseSshTarget('ssh -p 2222 admin@server');
    expect(result?.user, 'admin');
    expect(result?.host, 'server');
    expect(result?.port, 2222);
  });
}
