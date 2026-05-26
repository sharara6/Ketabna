import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ketabna/core/router/app_router.dart';
import 'package:ketabna/core/router/notification_navigation.dart';
import 'package:ketabna/core/services/notification_service.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/utils/platform_utils.dart';
import 'package:ketabna/core/widgets/notification_toast.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/firebase_options.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Arabic + English calendar/time symbols for DateFormat (chat, etc.)
  await initializeDateFormatting('en', null);
  await initializeDateFormatting('ar', null);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Register background message handler before any other Firebase calls.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Enable App Check for enhanced security
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,
    appleProvider: AppleProvider.appAttest,
  );

  // Firestore offline persistence: phone (Android/iOS) only
  if (isMobilePlatform) {
    try {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (_) {}
  }
  runApp(
    const ProviderScope(
      child: KetabnaApp(),
    ),
  );
}

class KetabnaApp extends ConsumerWidget {
  const KetabnaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final isRtl = locale.languageCode == 'ar';

    ref.listen(authStateProvider, (prev, next) {
      next.when(
        loading: () => ref.read(authRefreshNotifierProvider).setLoading(),
        data: (user) => ref.read(authRefreshNotifierProvider).setUser(user),
        error: (_, __) => ref.read(authRefreshNotifierProvider).setUser(null),
      );
    });

    ref.listen(currentUserDataProvider, (prev, next) {
      next.whenOrNull(
        data: (userModel) {
          if (userModel == null) {
            // Only treat as "document deleted" if we previously had user data.
            // New users can get one null emission before Firestore doc is in the stream.
            final hadUserData = prev?.valueOrNull != null;
            if (hadUserData) {
              ref.read(authRefreshNotifierProvider).onUserDocumentDeleted();
            }
          } else {
            final complete = userModel.favoriteGenres.isNotEmpty &&
                userModel.languages.isNotEmpty;
            ref
                .read(authRefreshNotifierProvider)
                .setOnboardingComplete(complete);
          }
        },
      );
    });

    final goRouter = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'SwaPook - BookSwap Egypt',
      theme: AppTheme.lightThemeForLocale(locale),
      locale: locale,
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: NotificationNavigationListener(
          child: NotificationToastWrapper(child: child!),
        ),
      ),
      routerConfig: goRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
