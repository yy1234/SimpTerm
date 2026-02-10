import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/group_providers.dart';
import 'package:simptem/core/di/tag_providers.dart';
import 'package:simptem/core/theme/design_tokens.dart';
import 'package:simptem/core/theme/terminal_theme.dart';
import 'package:simptem/core/widgets/app_text_field.dart';
import 'package:simptem/features/hosts/application/host_form_controller.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/groups/data/models/group.dart';
import 'package:simptem/features/tags/data/models/tag.dart';
import 'package:simptem/l10n/app_localizations.dart';

class HostFormPage extends ConsumerStatefulWidget {
  final Host? initialHost;
  const HostFormPage({super.key, this.initialHost});

  @override
  ConsumerState<HostFormPage> createState() => _HostFormPageState();
}

class _HostFormPageState extends ConsumerState<HostFormPage> {
  late final TextEditingController _hostController;
  late final TextEditingController _usernameController;
  late final TextEditingController _aliasController;
  late final TextEditingController _portController;
  late final TextEditingController _passwordController;
  late final TextEditingController _privateKeyController;
  late final TextEditingController _passphraseController;

  @override
  void initState() {
    super.initState();
    final state = ref.read(
      hostFormControllerProvider(initial: widget.initialHost),
    );
    _hostController = TextEditingController(text: state.hostname);
    _usernameController = TextEditingController(text: state.username);
    _aliasController = TextEditingController(text: state.alias);
    _portController = TextEditingController(text: state.port.toString());
    _passwordController = TextEditingController(text: state.password);
    _privateKeyController = TextEditingController(text: state.privateKey);
    _passphraseController = TextEditingController(text: state.passphrase);
  }

  @override
  void dispose() {
    _hostController.dispose();
    _usernameController.dispose();
    _aliasController.dispose();
    _portController.dispose();
    _passwordController.dispose();
    _privateKeyController.dispose();
    _passphraseController.dispose();
    super.dispose();
  }

  Future<void> _showCreateGroupDialog() async {
    final loc = AppLocalizations.of(context)!;
    final textController = TextEditingController();
    final repo = ref.read(groupRepositoryProvider);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(loc.newGroup),
          content: TextField(
            controller: textController,
            autofocus: true,
            decoration: InputDecoration(hintText: loc.groupNameHint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(loc.cancel),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(textController.text.trim()),
              child: Text(loc.save),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (name != null && name.isNotEmpty) {
      final group = Group()..name = name;
      await repo.upsert(group);
    }
  }

  Future<void> _showCreateTagDialog() async {
    final loc = AppLocalizations.of(context)!;
    final textController = TextEditingController();
    final repo = ref.read(tagRepositoryProvider);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(loc.newTag),
          content: TextField(
            controller: textController,
            autofocus: true,
            decoration: InputDecoration(hintText: loc.tagNameHint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(loc.cancel),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(textController.text.trim()),
              child: Text(loc.save),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (name != null && name.isNotEmpty) {
      final tag = Tag()..name = name;
      await repo.upsert(tag);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final controller = ref.read(
      hostFormControllerProvider(initial: widget.initialHost).notifier,
    );
    final state = ref.watch(
      hostFormControllerProvider(initial: widget.initialHost),
    );

    final groupsAsync = ref.watch(groupsStreamProvider);
    final tagsAsync = ref.watch(tagsStreamProvider);
    final groups = groupsAsync.valueOrNull ?? const <Group>[];
    final tags = tagsAsync.valueOrNull ?? const <Tag>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialHost == null ? loc.addHost : loc.editHost),
        actions: [
          TextButton(
            onPressed: state.isValid && !state.isLoading
                ? () async {
                    final navigator = Navigator.of(context);
                    final ok = await controller.save();
                    if (!mounted || !ok) return;
                    navigator.pop();
                  }
                : null,
            child: Text(loc.save),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppInsets.pageLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Connection section ────────────────────────
            _SectionHeader(title: loc.sectionConnection),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: loc.quickConnectHostLabel,
              icon: Icons.language,
              hint: loc.quickConnectHostHint,
              controller: _hostController,
              onChanged: controller.updateHost,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: AppTextField(
                    label: loc.quickConnectUsername,
                    icon: Icons.person_outline,
                    hint: loc.quickConnectUsernameHint,
                    controller: _usernameController,
                    onChanged: controller.updateUsername,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    label: loc.quickConnectPort,
                    icon: Icons.numbers,
                    hint: '22',
                    controller: _portController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final parsed = int.tryParse(value);
                      if (parsed != null) controller.updatePort(parsed);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xxl),

            // ─── Authentication section ────────────────────
            _SectionHeader(title: loc.sectionAuthentication),
            const SizedBox(height: AppSpacing.md),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'password',
                  label: Text(loc.quickConnectPassword),
                ),
                ButtonSegment(
                  value: 'key',
                  label: Text(loc.quickConnectPrivateKey),
                ),
              ],
              selected: {state.authType},
              onSelectionChanged: (value) =>
                  controller.updateAuthType(value.first),
            ),
            const SizedBox(height: AppSpacing.md),

            if (state.authType == 'password')
              AppTextField(
                label: loc.quickConnectPassword,
                icon: Icons.lock_outline,
                obscure: true,
                hint: loc.quickConnectPasswordHint,
                controller: _passwordController,
                onChanged: controller.updatePassword,
              ),

            if (state.authType == 'key') ...[
              AppTextField(
                label: loc.quickConnectPrivateKey,
                icon: Icons.key_outlined,
                hint: loc.quickConnectPrivateKeyHint,
                controller: _privateKeyController,
                onChanged: controller.updatePrivateKey,
                minLines: 3,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          final result = await FilePicker.platform.pickFiles(
                            type: FileType.custom,
                            allowedExtensions: ['pem', 'key', 'ppk'],
                          );
                          final path = result?.files.single.path;
                          if (path == null) return;
                          final content = await File(path).readAsString();
                          controller.updatePrivateKey(content);
                          _privateKeyController.text = content;
                        } catch (_) {}
                      },
                      icon: const Icon(Icons.upload_file_outlined, size: 18),
                      label: Text(loc.quickConnectImportKeyFile),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final data = await Clipboard.getData('text/plain');
                        final text = data?.text ?? '';
                        if (text.trim().isNotEmpty) {
                          controller.updatePrivateKey(text);
                          _privateKeyController.text = text;
                        }
                      },
                      icon: const Icon(Icons.content_paste, size: 18),
                      label: Text(loc.quickConnectPasteKey),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: loc.quickConnectPassphrase,
                icon: Icons.lock_open_outlined,
                hint: loc.quickConnectEnterField(loc.quickConnectPassphrase),
                controller: _passphraseController,
                onChanged: controller.updatePassphrase,
              ),
            ],

            const SizedBox(height: AppSpacing.xxl),

            // ─── Identity section ──────────────────────────
            _SectionHeader(title: loc.sectionIdentity),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: loc.aliasLabel,
              icon: Icons.label_outline,
              hint: loc.aliasHint,
              controller: _aliasController,
              onChanged: controller.updateAlias,
            ),

            const SizedBox(height: AppSpacing.xxl),

            // ─── Organization section ──────────────────────
            _SectionHeader(title: loc.sectionOrganization),
            const SizedBox(height: AppSpacing.md),

            // Group.
            Row(
              children: [
                Text(
                  loc.groupLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  key: const Key('add-group-button'),
                  onPressed: _showCreateGroupDialog,
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(loc.add),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<int?>(
              initialValue: state.groupId,
              isExpanded: true,
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(loc.none)),
                for (final group in groups)
                  DropdownMenuItem<int?>(
                    value: group.id,
                    child: Text(group.name),
                  ),
              ],
              onChanged: controller.updateGroup,
            ),

            const SizedBox(height: AppSpacing.lg),

            // Tags.
            Row(
              children: [
                Text(
                  loc.tagsLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  key: const Key('add-tag-button'),
                  onPressed: _showCreateTagDialog,
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(loc.add),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final tag in tags)
                  FilterChip(
                    label: Text(tag.name),
                    selected: state.tagIds.contains(tag.id),
                    onSelected: (selected) {
                      final next = List<int>.from(state.tagIds);
                      if (selected) {
                        if (!next.contains(tag.id)) next.add(tag.id);
                      } else {
                        next.remove(tag.id);
                      }
                      controller.updateTags(next);
                    },
                  ),
              ],
            ),

            const SizedBox(height: AppSpacing.xxl),

            // ─── Terminal section ──────────────────────────
            _SectionHeader(title: loc.sectionTerminal),
            const SizedBox(height: AppSpacing.md),

            Text(
              loc.settingsTerminalTheme,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String?>(
              initialValue: state.terminalThemeIdOverride,
              isExpanded: true,
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(_hostTerminalFollowGlobalLabel(loc)),
                ),
                DropdownMenuItem<String?>(
                  value: 'system',
                  child: Text(loc.terminalThemeFollowSystem),
                ),
                for (final preset in AppTerminalTheme.presets)
                  DropdownMenuItem<String?>(
                    value: preset.id,
                    child: Text(preset.name),
                  ),
              ],
              onChanged: controller.updateTerminalThemeIdOverride,
            ),

            const SizedBox(height: AppSpacing.lg),

            Text(
              loc.settingsFontSize,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<double?>(
              initialValue: state.terminalFontSizeOverride,
              isExpanded: true,
              items: [
                DropdownMenuItem<double?>(
                  value: null,
                  child: Text(_hostTerminalFollowGlobalLabel(loc)),
                ),
                for (final size in const [
                  10.0,
                  12.0,
                  14.0,
                  16.0,
                  18.0,
                  20.0,
                  22.0,
                  24.0,
                ])
                  DropdownMenuItem<double?>(
                    value: size,
                    child: Text(size.toStringAsFixed(0)),
                  ),
              ],
              onChanged: controller.updateTerminalFontSizeOverride,
            ),

            const SizedBox(height: AppSpacing.lg),

            Text(
              loc.settingsCursorStyle,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String?>(
              initialValue: state.terminalCursorStyleOverride,
              isExpanded: true,
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(_hostTerminalFollowGlobalLabel(loc)),
                ),
                DropdownMenuItem<String?>(
                  value: 'block',
                  child: Text(loc.cursorStyleBlock),
                ),
                DropdownMenuItem<String?>(
                  value: 'underline',
                  child: Text(loc.cursorStyleUnderline),
                ),
                DropdownMenuItem<String?>(
                  value: 'bar',
                  child: Text(loc.cursorStyleBar),
                ),
              ],
              onChanged: controller.updateTerminalCursorStyleOverride,
            ),

            // ─── Error ─────────────────────────────────────
            if (state.error != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                state.error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _hostTerminalFollowGlobalLabel(AppLocalizations loc) {
  return loc.hostTerminalFollowGlobal;
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.primary,
      ),
    );
  }
}
