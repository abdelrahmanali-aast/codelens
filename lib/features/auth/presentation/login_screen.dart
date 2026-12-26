import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/state_views.dart';
import '../../home/presentation/main_shell.dart';
import '../data/auth_service.dart';
import 'auth_providers.dart';
import 'auth_widgets.dart';
import 'sign_up_screen.dart';

/// Screen 3: email, Google and GitHub sign-in, forgot password.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn(Future<void> Function(AuthService) action) async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final auth = ref.read(authServiceProvider);
    try {
      await action(auth);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(builder: (_) => const MainShell()),
        (_) => false,
      );
    } on EmailNotVerifiedException {
      if (mounted) await _askToVerify(auth);
      await auth.signOut();
    } catch (error) {
      if (mounted) showMessage(context, authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _askToVerify(AuthService auth) async {
    final resend = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Verify your email'),
        content: const Text(
          'Open the link we sent to your email, then log in again. '
          'Check the spam folder too.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Resend email'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (resend != true) return;
    try {
      await auth.resendVerification();
      if (mounted) showMessage(context, 'Verification email sent.');
    } catch (error) {
      if (mounted) showMessage(context, authErrorMessage(error));
    }
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (validateEmail(email) != null) {
      showMessage(context, 'Type your email first, then tap the link again.');
      return;
    }
    try {
      await ref.read(authServiceProvider).sendPasswordReset(email);
      if (mounted) {
        showMessage(
          context,
          'If an account exists for $email, a reset link was sent.',
        );
      }
    } catch (error) {
      if (mounted) showMessage(context, authErrorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthLayout(
        title: 'Welcome back',
        subtitle: 'Log in to CodeLens',
        children: [
          Form(
            key: _form,
            // Errors disappear as soon as the user fixes the value.
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              children: [
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  validator: validateEmail,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                ),
                const SizedBox(height: 12),
                PasswordField(controller: _password),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _busy ? null : _forgotPassword,
              child: const Text('Forgot password?'),
            ),
          ),
          FilledButton(
            onPressed: _busy
                ? null
                : () {
                    if (_form.currentState!.validate()) {
                      _signIn(
                        (auth) =>
                            auth.signIn(_email.text.trim(), _password.text),
                      );
                    }
                  },
            child: _busy ? const ButtonSpinner() : const Text('Log in'),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(child: Divider()),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('or'),
              ),
              Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => _signIn((auth) => auth.signInWithGoogle()),
            icon: const Text(
              'G',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            label: const Text('Continue with Google'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => _signIn((auth) => auth.signInWithGitHub()),
            icon: const Icon(Icons.code),
            label: const Text('Continue with GitHub'),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _busy
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const SignUpScreen(),
                    ),
                  ),
            child: const Text('New here? Create an account'),
          ),
        ],
      ),
    );
  }
}
