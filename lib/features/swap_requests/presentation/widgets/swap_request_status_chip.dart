import 'package:flutter/material.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/features/swap_requests/domain/models/swap_request_model.dart';

/// Status pill for swap requests (list cards + detail): accent text color, fill at 6% opacity.
class SwapRequestStatusChip extends StatelessWidget {
  const SwapRequestStatusChip({
    super.key,
    required this.theme,
    required this.status,
    required this.t,
  });

  final ThemeData theme;
  final SwapRequestStatus status;
  final AppStrings t;

  static const double _cornerRadius = 20;
  static const double _fillOpacity = 0.06;

  @override
  Widget build(BuildContext context) {
    final (label, accent) = switch (status) {
      SwapRequestStatus.pending => (t.statusPending, AppTheme.swapStatusPending),
      SwapRequestStatus.accepted => (t.statusAccepted, AppTheme.clubsCreateActionColor),
      SwapRequestStatus.declined => (t.statusDeclined, AppTheme.swapStatusDeclined),
      SwapRequestStatus.completed => (t.statusCompleted, AppTheme.swapStatusCompleted),
      SwapRequestStatus.cancelled => (t.statusCancelled, AppTheme.swapStatusCancelled),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: _fillOpacity),
        borderRadius: BorderRadius.circular(_cornerRadius),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: accent,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
