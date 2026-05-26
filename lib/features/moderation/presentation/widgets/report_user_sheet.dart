import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/moderation/data/repositories/report_repository.dart';
import 'package:ketabna/features/moderation/domain/models/report_context_type.dart';

/// Shows report reasons; returns `true` if a report was submitted.
Future<bool> showReportUserSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String reportedUserId,
  required String reportedUserName,
  required ReportContextType contextType,
  String? contextId,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => _ReportUserSheet(
      reportedUserId: reportedUserId,
      reportedUserName: reportedUserName,
      contextType: contextType,
      contextId: contextId,
    ),
  );
  return result == true;
}

class _ReportUserSheet extends ConsumerStatefulWidget {
  const _ReportUserSheet({
    required this.reportedUserId,
    required this.reportedUserName,
    required this.contextType,
    this.contextId,
  });

  final String reportedUserId;
  final String reportedUserName;
  final ReportContextType contextType;
  final String? contextId;

  @override
  ConsumerState<_ReportUserSheet> createState() => _ReportUserSheetState();
}

class _ReportUserSheetState extends ConsumerState<_ReportUserSheet> {
  String? _selectedReason;
  final _detailsController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  List<({String code, String label})> _reasons(AppStrings t) => [
        (code: 'harassment', label: t.reportReasonHarassment),
        (code: 'spam', label: t.reportReasonSpam),
        (code: 'inappropriate', label: t.reportReasonInappropriate),
        (code: 'scam', label: t.reportReasonScam),
        (code: 'other', label: t.reportReasonOther),
      ];

  Future<void> _submit() async {
    if (_selectedReason == null || _submitting) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _submitting = true);
    try {
      await ref.read(reportRepositoryProvider).submitReport(
            reporterId: user.uid,
            reportedUserId: widget.reportedUserId,
            reasonCode: _selectedReason!,
            details: _detailsController.text,
            contextType: widget.contextType,
            contextId: widget.contextId,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        16,
        AppSpacing.screenHorizontal,
        16 + bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.reportUserTitle(widget.reportedUserName),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            t.reportUserSubtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          ..._reasons(t).map(
            (r) => RadioListTile<String>(
              value: r.code,
              groupValue: _selectedReason,
              title: Text(r.label),
              onChanged: _submitting
                  ? null
                  : (value) => setState(() => _selectedReason = value),
            ),
          ),
          if (_selectedReason == 'other') ...[
            const SizedBox(height: 8),
            TextField(
              controller: _detailsController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: t.reportDetailsHint,
                labelText: t.reportDetailsOptional,
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _selectedReason == null || _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(t.submitReport),
          ),
          TextButton(
            onPressed: _submitting ? null : () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
        ],
      ),
    );
  }
}
