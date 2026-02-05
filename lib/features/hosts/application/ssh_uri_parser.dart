class SshTarget {
  final String user;
  final String host;
  final int? port;

  const SshTarget({
    required this.user,
    required this.host,
    this.port,
  });
}

SshTarget? parseSshTarget(String input) {
  final raw = input.trim();
  if (raw.isEmpty) return null;

  final tokens = raw.split(RegExp(r'\s+'));
  if (tokens.isEmpty) return null;

  final parts = List<String>.from(tokens);
  if (parts.isNotEmpty && parts.first.toLowerCase() == 'ssh') {
    parts.removeAt(0);
  }

  String? user;
  String? host;
  int? port;

  for (var i = 0; i < parts.length; i++) {
    final token = parts[i];
    if (token == '-p' && i + 1 < parts.length) {
      port = int.tryParse(parts[i + 1]);
      i++;
      continue;
    }
    if (token.startsWith('-p') && token.length > 2) {
      port = int.tryParse(token.substring(2));
      continue;
    }
    if (token.contains('@')) {
      final atIndex = token.indexOf('@');
      if (atIndex > 0 && atIndex < token.length - 1) {
        user = token.substring(0, atIndex);
        host = token.substring(atIndex + 1);
      }
    }
  }

  if (host != null && host.contains(':') && port == null) {
    final lastColon = host.lastIndexOf(':');
    final portCandidate = int.tryParse(host.substring(lastColon + 1));
    if (portCandidate != null) {
      port = portCandidate;
      host = host.substring(0, lastColon);
    }
  }

  if (user == null || host == null || user.isEmpty || host.isEmpty) {
    return null;
  }

  return SshTarget(user: user, host: host, port: port);
}
