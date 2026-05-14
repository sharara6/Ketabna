import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/widgets/detail_screen_app_bar.dart';
import 'package:ketabna/features/clubs/presentation/screens/clubs_my_clubs_tab.dart';

class MyClubsScreen extends ConsumerWidget {
  const MyClubsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.get(ref.watch(localeProvider));

    return Scaffold(
      backgroundColor: AppTheme.clubsListScreenBackground,
      appBar: buildDetailScreenAppBar(
        context,
        title: t.myClubs,
        onBackPressed: () => context.pop(),
      ),
      body: const ClubsMyClubsTab(),
    );
  }
}
