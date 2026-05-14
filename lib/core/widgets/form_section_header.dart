import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Visual group title for stacked form fields: [AppSpacing.xl] above the divider,
/// grey divider, 20px to the 18px title, then [AppSpacing.xl] before the first field.
/// No leading icon.
class FormSectionHeader extends StatelessWidget {
  const FormSectionHeader({
    super.key,
    required this.title,
    this.showDividerAbove = true,
    this.gapAboveDivider = AppSpacing.xl,
  });

  final String title;
  final bool showDividerAbove;
  /// Vertical space before the divider (when [showDividerAbove] is true).
  final double gapAboveDivider;

  static const double _gapBelowDividerToTitle = 20;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dividerColor = scheme.outline.withValues(alpha: 0.55);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDividerAbove) ...[
          SizedBox(height: gapAboveDivider),
          Divider(
            height: 1,
            thickness: 1,
            color: dividerColor,
          ),
          const SizedBox(height: _gapBelowDividerToTitle),
        ],
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.2,
                color: scheme.onSurface,
              ),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
