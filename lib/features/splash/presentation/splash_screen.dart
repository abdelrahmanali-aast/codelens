import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/widgets/app_logo.dart';
import '../../auth/data/auth_service.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../auth/presentation/login_screen.dart';
import '../../home/presentation/main_shell.dart';
import '../../onboarding/presentation/onboarding_screen.dart';

/// Screen 1: animated logo, then Onboarding, Login or Home.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), _goNext);
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _goNext() {
    if (!mounted) return;
    final seen =
        ref.read(sharedPreferencesProvider).getBool(OnboardingScreen.seenKey) ??
        false;
    final user = ref.read(authServiceProvider).currentUser;
    final Widget next;
    if (!seen) {
      next = const OnboardingScreen();
    } else if (user != null && AuthService.isAllowed(user)) {
      next = const MainShell();
    } else {
      next = const LoginScreen();
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: _animation,
      curve: Curves.easeOutBack,
    );
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.6, end: 1.0).animate(curve),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogo(size: 128),
                const SizedBox(height: 20),
                Text(
                  'CodeLens',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
