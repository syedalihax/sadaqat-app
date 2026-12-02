import 'package:material_ui/material_ui.dart';

import 'app/connection_screen.dart';
import 'core/supabase_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeSupabase();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hisaab Kitab',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: ConnectionScreen(
        isConfigured: isSupabaseConfigured,
        onCheckConnection: checkSupabaseConnection,
      ),
    );
  }
}
