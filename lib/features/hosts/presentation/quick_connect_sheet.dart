import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/features/hosts/application/quick_connect_controller.dart';
import 'package:simptem/features/hosts/application/ssh_uri_parser.dart';
import 'package:simptem/features/terminal/presentation/terminal_page.dart';

class QuickConnectSheet extends ConsumerStatefulWidget {
  const QuickConnectSheet({super.key});

  @override
  ConsumerState<QuickConnectSheet> createState() => _QuickConnectSheetState();
}

class _QuickConnectSheetState extends ConsumerState<QuickConnectSheet> {
  final _hostController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _privateKeyController = TextEditingController();
  final _passphraseController = TextEditingController();
  final _portController = TextEditingController(text: '22');
  ProviderSubscription<QuickConnectState>? _subscription;

  @override
  void initState() {
    super.initState();
    final state = ref.read(quickConnectControllerProvider);
    _syncControllers(state);
    _subscription = ref.listenManual<QuickConnectState>(
      quickConnectControllerProvider,
      (_, next) => _syncControllers(next),
    );
  }

  @override
  void dispose() {
    _hostController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _privateKeyController.dispose();
    _passphraseController.dispose();
    _subscription?.close();
    _portController.dispose();
    super.dispose();
  }

  void _syncControllers(QuickConnectState state) {
    _setControllerText(_hostController, state.host);
    _setControllerText(_usernameController, state.username);
    _setControllerText(_passwordController, state.password);
    _setControllerText(_privateKeyController, state.privateKey);
    _setControllerText(_passphraseController, state.passphrase);
    _setControllerText(_portController, state.port.toString());
  }

  void _setControllerText(TextEditingController controller, String value) {
    if (controller.text == value) return;
    controller.value = controller.value.copyWith(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  Future<void> _importFromClipboard() async {
    final controller = ref.read(quickConnectControllerProvider.notifier);
    final data = await Clipboard.getData('text/plain');
    final raw = data?.text ?? '';
    if (raw.trim().isEmpty) {
      controller.setError('剪贴板为空');
      return;
    }
    final parsed = parseSshTarget(raw);
    if (parsed == null) {
      controller.setError('无法解析 SSH 命令');
      return;
    }
    controller.updateHost(parsed.host);
    controller.updateUsername(parsed.user);
    if (parsed.port != null) {
      controller.updatePort(parsed.port!);
    }
  }

  Future<void> _importKeyFile() async {
    final controller = ref.read(quickConnectControllerProvider.notifier);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pem', 'key', 'ppk'],
      );
      final path = result?.files.single.path;
      if (path == null) return;
      final content = await File(path).readAsString();
      controller.updatePrivateKey(content);
    } catch (_) {
      controller.setError('读取私钥失败');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(quickConnectControllerProvider);
    final controller = ref.read(quickConnectControllerProvider.notifier);

    return Material(
      color: const Color(0xFF0B1220),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF334155),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('Quick Connect', style: theme.textTheme.titleLarge),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _importFromClipboard,
                      icon: const Icon(Icons.content_paste, size: 18),
                      label: const Text('导入命令'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SegmentedButton<AuthType>(
                  segments: const [
                    ButtonSegment(value: AuthType.password, label: Text('Password')),
                    ButtonSegment(value: AuthType.key, label: Text('Private Key')),
                  ],
                  selected: {state.authType},
                  onSelectionChanged: (value) {
                    controller.updateAuthType(value.first);
                  },
                ),
                const SizedBox(height: 16),
                _Field(
                  label: 'Host / IP',
                  icon: Icons.language,
                  hint: '192.168.0.10',
                  controller: _hostController,
                  onChanged: controller.updateHost,
                ),
                const SizedBox(height: 12),
                _Field(
                  label: 'Username',
                  icon: Icons.person_outline,
                  hint: 'root',
                  controller: _usernameController,
                  onChanged: controller.updateUsername,
                ),
                const SizedBox(height: 12),
                if (state.authType == AuthType.password)
                  _Field(
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscure: true,
                    hint: 'Required',
                    controller: _passwordController,
                    onChanged: controller.updatePassword,
                  ),
                if (state.authType == AuthType.key) ...[
                  _Field(
                    label: 'Private Key',
                    icon: Icons.key_outlined,
                    hint: '粘贴或导入私钥',
                    controller: _privateKeyController,
                    onChanged: controller.updatePrivateKey,
                    minLines: 4,
                    maxLines: 6,
                    keyboardType: TextInputType.multiline,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _importKeyFile,
                          icon: const Icon(Icons.upload_file_outlined, size: 18),
                          label: const Text('导入私钥文件'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final data = await Clipboard.getData('text/plain');
                            final text = data?.text ?? '';
                            if (text.trim().isEmpty) {
                              controller.setError('剪贴板为空');
                              return;
                            }
                            controller.updatePrivateKey(text);
                          },
                          icon: const Icon(Icons.content_paste, size: 18),
                          label: const Text('粘贴私钥'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Passphrase (optional)',
                    icon: Icons.lock_open_outlined,
                    controller: _passphraseController,
                    onChanged: controller.updatePassphrase,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _Field(
                        label: 'Port',
                        icon: Icons.numbers,
                        hint: '22',
                        controller: _portController,
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          final parsed = int.tryParse(value);
                          if (parsed != null) {
                            controller.updatePort(parsed);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SwitchListTile.adaptive(
                        value: state.saveHost,
                        onChanged: controller.toggleSaveHost,
                        title: const Text('Save'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
                if (state.error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    state.error!,
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.redAccent),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: state.isValid && !state.isLoading
                        ? () async {
                            final rootNavigator = Navigator.of(context, rootNavigator: true);
                            final ok = await controller.connect();
                            if (!mounted || !ok) return;
                            await rootNavigator.maybePop();
                            if (!mounted) return;
                            rootNavigator.push(
                              MaterialPageRoute(builder: (_) => const TerminalPage()),
                            );
                          }
                        : null,
                    child: state.isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Connect'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool obscure;
  final String? hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int? minLines;
  final int? maxLines;
  final TextInputType? keyboardType;

  const _Field({
    required this.label,
    required this.icon,
    required this.controller,
    required this.onChanged,
    this.hint,
    this.obscure = false,
    this.minLines,
    this.maxLines,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          minLines: minLines,
          maxLines: maxLines ?? 1,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
          cursorColor: theme.colorScheme.onSurface,
          decoration: InputDecoration(
            hintText: hint ?? 'Enter $label',
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: const Color(0xFF0B1220),
            hintStyle: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF1E293B)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF1E293B)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: theme.colorScheme.primary),
            ),
          ),
        ),
      ],
    );
  }
}
