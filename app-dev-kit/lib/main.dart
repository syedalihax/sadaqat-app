// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/env.dart';
import 'core/constants/app_info.dart';
import 'l10n/generated/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'app/router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Env.load();

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
  );

  runApp(const ProviderScope(child: SadaqatApp()));
}

class SadaqatApp extends ConsumerWidget {
  const SadaqatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    const backChannel = MethodChannel('com.sadaqat/sadaqat_back');
    backChannel.setMethodCallHandler((call) async {
      if (call.method != 'backPressed') return;
      if (router.canPop()) {
        router.pop();
        return;
      }

      final location = router.routeInformationProvider.value.uri.path;
      if (location != '/home' &&
          location != '/login' &&
          location != '/reset-password') {
        router.go('/home');
      }
    });

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (router.canPop()) {
          router.pop();
          return;
        }

        final location = router.routeInformationProvider.value.uri.path;
        if (location != '/home' &&
            location != '/login' &&
            location != '/reset-password') {
          router.go('/home');
        }
      },
      child: MaterialApp.router(
        title: kAppName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        locale: const Locale('ur'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          );
        },
        routerConfig: router,
      ),
    );
  }
}
