import 'package:flutter/material.dart';
import 'package:ketabna/core/theme/app_spacing.dart';

/// 12px label placed **above** a form control (not inside [InputDecoration]).
/// When [isRequired] is true, appends a red asterisk after [text].
class FormFieldLabel extends StatelessWidget {
  const FormFieldLabel({
    super.key,
    required this.text,
    this.isRequired = false,
  });

  final String text;
  final bool isRequired;

  static const double fontSize = 12;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: fontSize,
          height: 1.2,
          color: scheme.onSurface,
        );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: text),
          if (isRequired)
            TextSpan(
              text: ' *',
              style: base?.copyWith(
                color: scheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

/// [FormFieldLabel], then [AppSpacing.sm] gap (8px), then [child].
class LabeledFormField extends StatelessWidget {
  const LabeledFormField({
    super.key,
    required this.label,
    required this.child,
    this.isRequired = false,
  });

  final String label;
  final Widget child;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormFieldLabel(text: label, isRequired: isRequired),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }
}
