import 'package:flutter/material.dart';

enum ConnectionStatus {
  connected,
  connecting,
  error,
  disconnected,
  idle,
}

/// Semantic colored dot indicating connection status.
class StatusIndicator extends StatelessWidget {
  final ConnectionStatus status;
  final double size;

  const StatusIndicator({
    super.key,
    required this.status,
    this.size = 10,
  });

  Color _color(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      ConnectionStatus.connected => const Color(0xFF22C55E),
      ConnectionStatus.connecting => const Color(0xFFEAB308),
      ConnectionStatus.error => scheme.error,
      ConnectionStatus.disconnected => const Color(0xFF64748B),
      ConnectionStatus.idle => const Color(0xFF64748B),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _color(context),
        shape: BoxShape.circle,
      ),
    );
  }
}
