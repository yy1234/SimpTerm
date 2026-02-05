import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/features/terminal/application/terminal_session_controller.dart';
import 'package:simptem/features/terminal/data/ssh_session_manager.dart';

final sshSessionManagerProvider = Provider<TerminalSessionManager>((ref) {
  return SshSessionManager();
});

final terminalSessionControllerProvider =
    StateNotifierProvider<TerminalSessionController, TerminalSessionState>((ref) {
  final manager = ref.read(sshSessionManagerProvider);
  return TerminalSessionController(manager);
});
