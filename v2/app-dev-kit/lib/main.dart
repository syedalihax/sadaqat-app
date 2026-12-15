// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/env.dart';
import 'core/constants/app_info.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/clay_button.dart';
import 'core/widgets/clay_card.dart';
import 'core/widgets/clay_icon_button.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
  );

  runApp(const ProviderScope(child: SadaqatApp()));
}

class SadaqatApp extends StatelessWidget {
  const SadaqatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      locale: const Locale('ur'),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      onGenerateRoute: (settings) {
        if (kDebugMode && settings.name == '/design-gallery') {
          return MaterialPageRoute<void>(
            builder: (_) => const DesignGalleryScreen(),
            settings: settings,
          );
        }
        return null;
      },
      home: const _PhaseOnePlaceholder(),
    );
  }
}

class _PhaseOnePlaceholder extends StatelessWidget {
  const _PhaseOnePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ClayCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(kAppName, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                const Text('Phase 1 design system'),
                if (kDebugMode) ...[
                  const SizedBox(height: 16),
                  ClayButton(
                    label: 'Design Gallery',
                    onPressed: () =>
                        Navigator.of(context).pushNamed('/design-gallery'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DesignGalleryScreen extends StatelessWidget {
  const DesignGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Design Gallery'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Clay Card',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text('Noto Sans Arabic / RTL / 390px sample'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const ClayButton(label: 'Primary Teal Button', onPressed: null),
          const SizedBox(height: 16),
          const Row(
            children: [
              ClayIconButton(icon: Icons.notifications_none, onPressed: null),
              SizedBox(width: 12),
              ClayIconButton(icon: Icons.arrow_back, onPressed: null),
            ],
          ),
        ],
      ),
    );
  }
}
