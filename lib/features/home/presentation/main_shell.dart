import 'package:flutter/material.dart';

import '../../portfolio/presentation/portfolio_builder_screen.dart';
import '../../repositories/presentation/home_screen.dart';
import '../../repositories/presentation/search_screen.dart';
import '../../saved/presentation/saved_screen.dart';
import '../../settings/presentation/settings_screen.dart';

/// Bottom navigation between the five main sections.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  /// Tabs are built only after the first visit, to save API requests.
  final _visited = <int>{0};

  static const _screens = <Widget>[
    HomeScreen(),
    SearchScreen(),
    SavedScreen(),
    PortfolioBuilderScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _screens.length; i++)
            _visited.contains(i) ? _screens[i] : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() {
          // Close the keyboard left open by a text field of another tab.
          FocusManager.instance.primaryFocus?.unfocus();
          _index = i;
          _visited.add(i);
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.badge_outlined),
            selectedIcon: Icon(Icons.badge),
            label: 'Portfolio',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
