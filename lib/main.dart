import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/connection_screen.dart';
import 'app/router.dart';
import 'core/supabase_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeSupabase();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  AppRouter? _appRouter;

  @override
  void initState() {
    super.initState();
    if (isSupabaseConfigured) {
      _appRouter = AppRouter(Supabase.instance.client);
    }
  }

  @override
  void dispose() {
    _appRouter?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      useMaterial3: true,
    );

    final router = _appRouter;
    if (router == null) {
      return MaterialApp(
        title: 'Hisaab Kitab',
        theme: theme,
        debugShowCheckedModeBanner: false,
        home: ConnectionScreen(
          isConfigured: false,
          onCheckConnection: checkSupabaseConnection,
        ),
      );
    }

    return MaterialApp.router(
      title: 'Hisaab Kitab',
      theme: theme,
      debugShowCheckedModeBanner: false,
      routerConfig: router.router,
    );
  }
}
