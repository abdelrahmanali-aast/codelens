import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../auth/data/auth_service.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../auth/presentation/login_screen.dart';
import '../../developer/presentation/developer_screen.dart';

/// Screen 13: user information, GitHub linking, theme and logout.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _linking = false;

  Future<void> _linkGitHub() async {
    setState(() => _linking = true);
    try {
      final username = await ref.read(authServiceProvider).linkGitHub();
      if (mounted) {
        showMessage(context, 'GitHub linked: ${username ?? 'done'}');
      }
    } catch (error) {
      if (mounted) showMessage(context, authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _linking = false);
    }
  }

  Future<void> _logout() async {
    try {
      await ref.read(authServiceProvider).signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } catch (error) {
      if (mounted) showMessage(context, authErrorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final githubLinked =
        user?.providerData.any((p) => p.providerId == 'github.com') ?? false;
    final username = profile?.githubUsername ?? '';
    final name = profile?.name.isNotEmpty == true
        ? profile!.name
        : user?.displayName ?? 'CodeLens user';
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: UserAvatar(url: user?.photoURL, name: name, radius: 28),
              title: Text(name),
              subtitle: Text(user?.email ?? ''),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text('GitHub account'),
                  subtitle: Text(
                    githubLinked
                        ? 'Linked${username.isEmpty ? '' : ' as @$username'}'
                        : username.isEmpty
                        ? 'Not linked'
                        : 'Portfolio username: @$username (not linked)',
                  ),
                  trailing: githubLinked
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : TextButton(
                          onPressed: _linking ? null : _linkGitHub,
                          child: const Text('Link'),
                        ),
                ),
                if (username.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.person_search_outlined),
                    title: const Text('View my developer profile'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => DeveloperScreen(username: username),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Theme', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
            ],
            selected: {ref.watch(themeModeProvider)},
            onSelectionChanged: (s) =>
                ref.read(themeModeProvider.notifier).set(s.first),
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
          const SizedBox(height: 16),
          Text(
            'Repository and developer data from the GitHub REST API.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
