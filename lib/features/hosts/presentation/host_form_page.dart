import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/features/hosts/application/host_form_controller.dart';
import 'package:simptem/features/hosts/data/models/host.dart';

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

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(hostFormControllerProvider(initial: widget.initialHost).notifier);
    final state = ref.watch(hostFormControllerProvider(initial: widget.initialHost));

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
