import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/di/group_providers.dart';
import 'package:simptem/core/di/tag_providers.dart';
import 'package:simptem/features/hosts/application/host_form_controller.dart';
import 'package:simptem/features/hosts/data/models/host.dart';
import 'package:simptem/features/groups/data/models/group.dart';
import 'package:simptem/features/tags/data/models/tag.dart';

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

  @override
  void initState() {
    super.initState();
    final state = ref.read(hostFormControllerProvider(initial: widget.initialHost));
    _hostController = TextEditingController(text: state.hostname);
    _usernameController = TextEditingController(text: state.username);
    _aliasController = TextEditingController(text: state.alias);
    _portController = TextEditingController(text: state.port.toString());
  }

  @override
  void dispose() {
    _hostController.dispose();
    _usernameController.dispose();
    _aliasController.dispose();
    _portController.dispose();
    super.dispose();
  }

  Future<void> _showCreateGroupDialog(BuildContext context) async {
    final controller = TextEditingController();
    final repo = ref.read(groupRepositoryProvider);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('New Group'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Group name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Save'),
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

  Future<void> _showCreateTagDialog(BuildContext context) async {
    final controller = TextEditingController();
    final repo = ref.read(tagRepositoryProvider);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('New Tag'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Tag name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Save'),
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
    final controller = ref.read(hostFormControllerProvider(initial: widget.initialHost).notifier);
    final state = ref.watch(hostFormControllerProvider(initial: widget.initialHost));

    final groupsAsync = ref.watch(groupsStreamProvider);
    final tagsAsync = ref.watch(tagsStreamProvider);
    final groups = groupsAsync.valueOrNull ?? const <Group>[];
    final tags = tagsAsync.valueOrNull ?? const <Tag>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialHost == null ? '新增主机' : '编辑主机'),
        actions: [
          TextButton(
            onPressed: state.isValid && !state.isLoading
                ? () async {
                    final ok = await controller.save();
                    if (!mounted || !ok) return;
                    Navigator.of(context).pop();
                  }
                : null,
            child: const Text('保存'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Host / IP'),
            TextField(
              controller: _hostController,
              onChanged: controller.updateHost,
            ),
            const SizedBox(height: 12),
            const Text('Username'),
            TextField(
              controller: _usernameController,
              onChanged: controller.updateUsername,
            ),
            const SizedBox(height: 12),
            const Text('Alias'),
            TextField(
              controller: _aliasController,
              onChanged: controller.updateAlias,
            ),
            const SizedBox(height: 12),
            const Text('Port'),
            TextField(
              controller: _portController,
              keyboardType: TextInputType.number,
              onChanged: (value) {
                final parsed = int.tryParse(value);
                if (parsed != null) controller.updatePort(parsed);
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Group'),
                const Spacer(),
                TextButton.icon(
                  key: const Key('add-group-button'),
                  onPressed: () => _showCreateGroupDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            DropdownButtonFormField<int?>(
              value: state.groupId,
              isExpanded: true,
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('None'),
                ),
                for (final group in groups)
                  DropdownMenuItem<int?>(
                    value: group.id,
                    child: Text(group.name),
                  ),
              ],
              onChanged: controller.updateGroup,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Tags'),
                const Spacer(),
                TextButton.icon(
                  key: const Key('add-tag-button'),
                  onPressed: () => _showCreateTagDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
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
            if (state.error != null) ...[
              const SizedBox(height: 8),
              Text(state.error!, style: const TextStyle(color: Colors.redAccent)),
            ],
          ],
        ),
      ),
    );
  }
}
