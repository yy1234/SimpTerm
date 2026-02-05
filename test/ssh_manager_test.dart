import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';

void main() {
  test('keepAlive interval stored', () {
    final m = SshSessionManager(keepAliveSeconds: 20);
    expect(m.keepAliveSeconds, 20);
  });
}
