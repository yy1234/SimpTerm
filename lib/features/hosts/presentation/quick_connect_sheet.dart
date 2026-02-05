import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/features/hosts/application/quick_connect_controller.dart';
import 'package:simptem/features/hosts/application/ssh_uri_parser.dart';
import 'package:simptem/features/terminal/presentation/terminal_page.dart';
import 'package:simptem/l10n/app_localizations.dart';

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

  String? _errorMessage(QuickConnectError? error, String? details, AppLocalizations loc) {
    if (error == null) return null;
    return switch (error) {
      QuickConnectError.clipboardEmpty => loc.errorClipboardEmpty,
      QuickConnectError.invalidSshCommand => loc.errorInvalidSshCommand,
      QuickConnectError.readKeyFailed => loc.errorReadKeyFailed,
      QuickConnectError.incompleteForm => loc.errorIncompleteForm,
      QuickConnectError.connectFailed =>
        details != null && details.trim().isNotEmpty
            ? loc.errorConnectionFailedWithDetails(details)
            : loc.errorConnectFailed,
    };
  }

  Future<void> _importFromClipboard() async {
    final controller = ref.read(quickConnectControllerProvider.notifier);
    final data = await Clipboard.getData('text/plain');
    final raw = data?.text ?? '';
    if (raw.trim().isEmpty) {
      controller.setError(QuickConnectError.clipboardEmpty);
      return;
    }
    final parsed = parseSshTarget(raw);
    if (parsed == null) {
      controller.setError(QuickConnectError.invalidSshCommand);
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
      controller.setError(QuickConnectError.readKeyFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final state = ref.watch(quickConnectControllerProvider);
    final controller = ref.read(quickConnectControllerProvider.notifier);
    final errorText = _errorMessage(state.error, state.errorDetails, loc);
    final surface = theme.colorScheme.surface;
    final outlineVariant = theme.colorScheme.outlineVariant;

    return Material(
      color: surface,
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
                      color: outlineVariant,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(loc.quickConnectTitle, style: theme.textTheme.titleLarge),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _importFromClipboard,
                      icon: const Icon(Icons.content_paste, size: 18),
                      label: Text(loc.quickConnectImport),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SegmentedButton<AuthType>(
                  segments: [
                    ButtonSegment(value: AuthType.password, label: Text(loc.quickConnectPassword)),
                    ButtonSegment(value: AuthType.key, label: Text(loc.quickConnectPrivateKey)),
                  ],
                  selected: {state.authType},
                  onSelectionChanged: (value) {
                    controller.updateAuthType(value.first);
                  },
                ),
                const SizedBox(height: 16),
                _Field(
                  label: loc.quickConnectHostLabel,
                  icon: Icons.language,
                  hint: loc.quickConnectHostHint,
                  controller: _hostController,
                  onChanged: controller.updateHost,
                ),
                const SizedBox(height: 12),
                _Field(
                  label: loc.quickConnectUsername,
                  icon: Icons.person_outline,
                  hint: loc.quickConnectUsernameHint,
                  controller: _usernameController,
                  onChanged: controller.updateUsername,
                ),
                const SizedBox(height: 12),
                if (state.authType == AuthType.password)
                  _Field(
                    label: loc.quickConnectPassword,
                    icon: Icons.lock_outline,
                    obscure: true,
                    hint: loc.quickConnectPasswordHint,
                    controller: _passwordController,
                    onChanged: controller.updatePassword,
                  ),
                if (state.authType == AuthType.key) ...[
                  _Field(
                    label: loc.quickConnectPrivateKey,
                    icon: Icons.key_outlined,
                    hint: loc.quickConnectPrivateKeyHint,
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
                          label: Text(loc.quickConnectImportKeyFile),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final data = await Clipboard.getData('text/plain');
                            final text = data?.text ?? '';
                            if (text.trim().isEmpty) {
                              controller.setError(QuickConnectError.clipboardEmpty);
                              return;
                            }
                            controller.updatePrivateKey(text);
                          },
                          icon: const Icon(Icons.content_paste, size: 18),
                          label: Text(loc.quickConnectPasteKey),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: loc.quickConnectPassphrase,
                    icon: Icons.lock_open_outlined,
                    hint: loc.quickConnectEnterField(loc.quickConnectPassphrase),
                    controller: _passphraseController,
                    onChanged: controller.updatePassphrase,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _Field(
                        label: loc.quickConnectPort,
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
                        title: Text(loc.quickConnectSave),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    errorText,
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
                        : Text(loc.quickConnectConnect),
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
            hintText: hint,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: theme.colorScheme.surfaceVariant,
            hintStyle: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: theme.colorScheme.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: theme.colorScheme.outline),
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
