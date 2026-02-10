import 'package:flutter/material.dart';
import 'package:simptem/core/theme/design_tokens.dart';

/// Reusable text field with label and optional icon.
///
/// Uses the global [InputDecorationTheme] from [AppTheme] and only
/// applies field-specific props (label, icon, hint, obscure, etc.).
class AppTextField extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool obscure;
  final String? hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final int? minLines;
  final int? maxLines;
  final TextInputType? keyboardType;
  final String? errorText;
  final bool readOnly;
  final VoidCallback? onTap;

  const AppTextField({
    super.key,
    required this.label,
    this.icon,
    this.obscure = false,
    this.hint,
    this.controller,
    this.onChanged,
    this.minLines,
    this.maxLines,
    this.keyboardType,
    this.errorText,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: controller,
          obscureText: obscure,
          minLines: minLines,
          maxLines: maxLines ?? 1,
          keyboardType: keyboardType,
          onChanged: onChanged,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon != null ? Icon(icon) : null,
            errorText: errorText,
          ),
        ),
      ],
    );
  }
}
