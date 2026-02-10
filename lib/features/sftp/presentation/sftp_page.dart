import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/hosts_providers.dart';
import 'package:simptem/core/di/security_providers.dart';
import 'package:simptem/core/di/terminal_providers.dart';
import 'package:simptem/features/hosts/application/host_credentials.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/sftp/data/sftp_gateway.dart';
import 'package:simptem/features/terminal/data/ssh_session_models.dart';

class SftpPage extends ConsumerStatefulWidget {
  const SftpPage({super.key});

  @override
  ConsumerState<SftpPage> createState() => _SftpPageState();
}

class _SftpPageState extends ConsumerState<SftpPage> {
  bool _isLoading = true;
  bool _noActiveConnection = false;
  String? _error;
  String _currentPath = '.';
  List<SftpEntry> _entries = const [];

  SftpConnectionConfig? _lastConfig;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDirectory('.');
    });
  }

  Future<void> _loadDirectory(String path) async {
    setState(() {
      _isLoading = true;
      _error = null;
      _noActiveConnection = false;
    });

    final config = await _resolveActiveConnectionConfig();
    if (!mounted || config == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final gateway = ref.read(sftpGatewayProvider);
      final result = await gateway.listDirectory(config: config, path: path);
      if (!mounted) return;
      setState(() {
        _lastConfig = config;
        _currentPath = result.absolutePath;
        _entries = result.entries;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<SftpConnectionConfig?> _resolveActiveConnectionConfig() async {
    final active = ref.read(connectionsManagerProvider).activeConnection;
    if (active == null) {
      _noActiveConnection = true;
      return null;
    }

    final repository = ref.read(hostRepositoryProvider);
    final hosts = await repository.getAll();
    final host = _findSavedHost(
      hosts,
      active.host,
      active.port,
      active.username,
    );
    if (host == null) {
      _error = 'No saved host found for active connection';
      return null;
    }

    final vault = ref.read(credentialVaultProvider);
    final raw = await vault.read(
      credentialId(
        host: host.hostname,
        port: host.port,
        username: host.username,
        authType: host.authType,
      ),
    );
    if (raw == null) {
      _error = 'Missing credentials for active host';
      return null;
    }

    HostCredentialPayload payload;
    try {
      payload = decodeCredentialPayload(raw);
    } catch (_) {
      _error = 'Corrupt credentials payload';
      return null;
    }

    final auth = payload.authType == 'password'
        ? SshAuth.password(payload.password ?? '')
        : SshAuth.key(
            privateKey: payload.privateKey ?? '',
            passphrase: payload.passphrase?.trim().isEmpty == true
                ? null
                : payload.passphrase,
          );

    return SftpConnectionConfig(
      host: host.hostname,
      port: host.port,
      username: host.username,
      auth: auth,
    );
  }

  Host? _findSavedHost(
    List<Host> hosts,
    String host,
    int port,
    String username,
  ) {
    for (final item in hosts) {
      if (item.hostname == host &&
          item.port == port &&
          item.username == username) {
        return item;
      }
    }
    return null;
  }

  Future<void> _openDirectory(SftpEntry entry) async {
    final path = _joinPath(_currentPath, entry.name);
    await _loadDirectory(path);
  }

  Future<void> _goToParent() async {
    final parent = _parentPath(_currentPath);
    if (parent == null) return;
    await _loadDirectory(parent);
  }

  Future<void> _downloadFile(SftpEntry entry) async {
    final config = _lastConfig;
    if (config == null) {
      await _loadDirectory(_currentPath);
      return;
    }

    try {
      final gateway = ref.read(sftpGatewayProvider);
      final remotePath = _joinPath(_currentPath, entry.name);
      final bytes = await gateway.downloadFile(
        config: config,
        remotePath: remotePath,
      );

      final output = File(
        '${Directory.systemTemp.path}/simptem_${DateTime.now().millisecondsSinceEpoch}_${entry.name}',
      );
      await output.writeAsBytes(bytes, flush: true);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Downloaded ${entry.name} (${_formatBytes(bytes.length)})',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Download failed: $error')));
    }
  }

  String _joinPath(String base, String name) {
    if (base == '/') return '/$name';
    if (base.endsWith('/')) return '$base$name';
    return '$base/$name';
  }

  String? _parentPath(String path) {
    if (path == '/' || path == '.') return null;
    final normalized = path.endsWith('/') && path.length > 1
        ? path.substring(0, path.length - 1)
        : path;
    final index = normalized.lastIndexOf('/');
    if (index <= 0) return '/';
    return normalized.substring(0, index);
  }

  String _formatBytes(int value) {
    if (value < 1024) return '$value B';
    if (value < 1024 * 1024) return '${(value / 1024).toStringAsFixed(1)} KB';
    return '${(value / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SFTP Files'),
        actions: [
          IconButton(
            key: const Key('sftp-refresh-button'),
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : () => _loadDirectory(_currentPath),
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            key: const Key('sftp-up-button'),
            tooltip: 'Up',
            onPressed: _isLoading ? null : _goToParent,
            icon: const Icon(Icons.arrow_upward_rounded),
          ),
          IconButton(
            key: const Key('sftp-upload-button'),
            tooltip: 'Upload',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Upload: coming soon')),
              );
            },
            icon: const Icon(Icons.upload_rounded),
          ),
          IconButton(
            key: const Key('sftp-new-folder-button'),
            tooltip: 'New folder',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('New folder: coming soon')),
              );
            },
            icon: const Icon(Icons.create_new_folder_outlined),
          ),
        ],
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_noActiveConnection) {
      return const Center(
        key: Key('sftp-no-active-connection'),
        child: Text('No active SSH connection'),
      );
    }

    if (_error != null) {
      return Center(
        key: const Key('sftp-error-state'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          key: const Key('sftp-path-bar'),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLowest,
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Text(
            _currentPath,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ),
        Expanded(
          child: _entries.isEmpty
              ? const Center(child: Text('This folder is empty'))
              : ListView.separated(
                  itemCount: _entries.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = _entries[index];
                    return ListTile(
                      key: Key('sftp-entry-${entry.name}'),
                      leading: Icon(
                        entry.isDirectory
                            ? Icons.folder_outlined
                            : Icons.description_outlined,
                      ),
                      title: Text(entry.name),
                      subtitle: entry.isDirectory
                          ? null
                          : Text(_formatBytes(entry.size ?? 0)),
                      onTap: entry.isDirectory
                          ? () => _openDirectory(entry)
                          : null,
                      trailing: entry.isDirectory
                          ? const Icon(Icons.chevron_right)
                          : IconButton(
                              key: Key('sftp-download-${entry.name}'),
                              tooltip: 'Download',
                              onPressed: () => _downloadFile(entry),
                              icon: const Icon(Icons.download_rounded),
                            ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
