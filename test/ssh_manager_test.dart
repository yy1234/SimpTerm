import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';

void main() {
  test('defaults keepAlive to 15 seconds', () {
    final m = SshSessionManager();
    expect(m.keepAliveSeconds, 15);
  });
}
