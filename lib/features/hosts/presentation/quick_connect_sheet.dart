import 'package:flutter/material.dart';

class QuickConnectSheet extends StatelessWidget {
  const QuickConnectSheet({super.key});

  @override
  Widget build(BuildContext context) {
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
                Text('Quick Connect', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                const _Field(label: 'Host / IP', icon: Icons.language, hint: '192.168.0.10'),
                const SizedBox(height: 12),
                const _Field(label: 'Username', icon: Icons.person_outline, hint: 'root'),
                const SizedBox(height: 12),
                const _Field(label: 'Password', icon: Icons.lock_outline, obscure: true, hint: 'Required'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: _Field(label: 'Port', icon: Icons.numbers, hint: '22'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SwitchListTile.adaptive(
                        value: true,
                        onChanged: (_) {},
                        title: const Text('Save'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text('Connect'),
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

  const _Field({
    required this.label,
    required this.icon,
    this.hint,
    this.obscure = false,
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
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: hint ?? 'Enter $label',
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: const Color(0xFF0B1220),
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
