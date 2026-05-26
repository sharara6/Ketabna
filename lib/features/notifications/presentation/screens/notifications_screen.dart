import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/router/app_router.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/notification_navigation.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/notifications/data/repositories/notifications_repository.dart';
import 'package:ketabna/features/notifications/domain/models/notification_model.dart';
import 'package:ketabna/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:ketabna/features/notifications/presentation/widgets/notification_tile.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.get(ref.watch(localeProvider));
    final theme = Theme.of(context);
    final notificationsAsync = ref.watch(notificationsStreamProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.notifications),
        centerTitle: false,
        titleTextStyle: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          fontSize: 22,
        ),
        actions: [
          if (user != null)
            TextButton(
              onPressed: () => ref
                  .read(notificationsRepositoryProvider)
                  .markAllAsRead(user.uid),
              child: Text(
                t.notificationsMarkAllRead,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (notifications) {
          if (notifications.isEmpty) {
            return _EmptyState(t: t, theme: theme);
          }
          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              thickness: 0.5,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
              indent: 72,
            ),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return NotificationTile(
                notification: notification,
                onTap: () => _onTap(context, ref, notification),
              );
            },
          );
        },
      ),
    );
  }

  void _onTap(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) {
    if (!notification.isRead) {
      ref
          .read(notificationsRepositoryProvider)
          .markAsRead(notification.id);
    }
    final router = ref.read(goRouterProvider);
    if (router.canPop()) {
      router.pop();
    }
    navigateAppNotificationWithGoRouter(router, notification);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.t, required this.theme});

  final AppStrings t;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 64,
              color: theme.colorScheme.outlineVariant,
            ),
            const SizedBox(height: 16),
            Text(
              t.notificationsEmpty,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
