import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';

Future<void> showPremiumTrialModal(
  BuildContext context,
  WidgetRef ref, {
  required TrialTrigger trigger,
  required VoidCallback onActivated,
}) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _PremiumTrialDialog(trigger: trigger, onActivated: onActivated),
  );
}

class _PremiumTrialDialog extends ConsumerStatefulWidget {
  const _PremiumTrialDialog({
    required this.trigger,
    required this.onActivated,
  });

  final TrialTrigger trigger;
  final VoidCallback onActivated;

  @override
  ConsumerState<_PremiumTrialDialog> createState() => _PremiumTrialDialogState();
}

class _PremiumTrialDialogState extends ConsumerState<_PremiumTrialDialog> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(t.softLaunchGiftTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.softLaunchGiftSubtitle),
          const SizedBox(height: 10),
          Text('✓ ${t.premiumBenefitsUnlimitedBooks}'),
          Text('✓ ${t.premiumBenefitsUnlimitedClubs}'),
          Text('✓ ${t.premiumBenefitsCreateClubs}'),
          Text('✓ ${t.premiumBenefitsVerifiedBadge}'),
          Text('✓ ${t.premiumBenefitPriorityFeed}'),
          const SizedBox(height: 12),
          Text(
            t.softLaunchFreeNoPayment,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            t.softLaunchLaterPricing,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: Text(t.maybeLater),
        ),
        FilledButton(
          onPressed: _loading ? null : _activate,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(t.activateFreeTrial),
        ),
      ],
    );
  }

  Future<void> _activate() async {
    final user = ref.read(currentUserProvider);
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    if (user == null || userData == null) return;
    setState(() => _loading = true);
    try {
      await ref.read(premiumTrialServiceProvider).activateTrial(
            uid: user.uid,
            trigger: widget.trigger,
            signupDate: userData.createdAt,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      final expiresAt = DateTime.now().add(const Duration(days: 30));
      final t = AppStrings.get(ref.read(localeProvider));
      final locale = ref.read(localeProvider);
      final formatted = DateFormat.yMMMd(locale.toString()).format(expiresAt);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(t.premiumActivatedTitle),
          content: Text(t.premiumActivatedBody(formatted)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(t.startExploring),
            ),
          ],
        ),
      );
      widget.onActivated();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}

Future<void> showTrialEndedModal(
  BuildContext context,
  WidgetRef ref, {
  required TrialUsageStats usage,
}) async {
  final t = AppStrings.get(ref.read(localeProvider));
  final user = ref.read(currentUserProvider);
  final userData = ref.read(currentUserDataProvider).valueOrNull;
  await showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(t.trialEndedTitle),
      content: Text(
        t.trialEndedBody(
          usage.booksListed,
          usage.clubsJoined,
          usage.messagesSent,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.continueFree),
        ),
        FilledButton(
          onPressed: () async {
            if (user != null) {
              await ref.read(premiumTrialServiceProvider).joinWaitlist(
                    uid: user.uid,
                    email: userData?.email,
                  );
            }
            if (context.mounted) Navigator.of(context).pop();
          },
          child: Text(t.joinWaitlist),
        ),
      ],
    ),
  );
}
