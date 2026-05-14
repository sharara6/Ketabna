import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/widgets/premium_trial_modal.dart';

/// Shows the premium upgrade modal (benefits, pricing, Upgrade Now / Maybe Later).
/// Call from anywhere with [context] and [ref]. [onUpgrade] is for "Upgrade Now" (payment placeholder).
void showPremiumUpgradeModal(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onUpgrade,
  VoidCallback? onMaybeLater,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => _PremiumUpgradeDialog(
      onUpgrade: onUpgrade ??
          () async {
            Navigator.pop(ctx);
            await showPremiumTrialModal(
              context,
              ref,
              trigger: TrialTrigger.upgradeModal,
              onActivated: () {},
            );
          },
      onMaybeLater: onMaybeLater ?? () => Navigator.pop(ctx),
    ),
  );
}

class _PremiumUpgradeDialog extends ConsumerWidget {
  const _PremiumUpgradeDialog({
    required this.onUpgrade,
    required this.onMaybeLater,
  });

  final VoidCallback onUpgrade;
  final VoidCallback onMaybeLater;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final theme = Theme.of(context);
    final gold = const Color(0xFFD4AF37);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.workspace_premium, color: gold, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              t.premiumUpgradeTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.premiumBenefitsSection,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            _BenefitRow(icon: Icons.menu_book, text: t.premiumBenefitsUnlimitedBooks),
            _BenefitRow(icon: Icons.groups, text: t.premiumBenefitsUnlimitedClubs),
            _BenefitRow(icon: Icons.add_circle_outline, text: t.premiumBenefitsCreateClubs),
            _BenefitRow(icon: Icons.verified, text: t.premiumBenefitsVerifiedBadge),
            const SizedBox(height: 16),
            Text(
              t.premiumPricingSection,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              t.premiumPriceMonthly,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              t.premiumPriceYearly,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: onMaybeLater,
          child: Text(t.maybeLater),
        ),
        FilledButton(
          onPressed: onUpgrade,
          child: Text(t.upgradeNow),
        ),
      ],
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
