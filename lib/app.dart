import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/state_views.dart';
import 'features/splash/presentation/splash_screen.dart';

class CodeLensApp extends ConsumerWidget {
  const CodeLensApp({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'CodeLens',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      home: firebaseReady
          ? const SplashScreen()
          : const Scaffold(
              body: MessageView(
                icon: Icons.cloud_off,
                title: 'Firebase is not configured',
                message:
                    'Run "flutterfire configure" and rebuild the app. '
                    'The steps are in README.md.',
              ),
            ),
    );
  }
}
