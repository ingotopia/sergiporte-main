import 'package:flutter/material.dart';

import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../passport/passport_screen.dart';
import '../profile/profile_screen.dart';

/// The shell: bottom navigation with Início, Explorar, Passaporte and Perfil
/// (docs/navigation.md). The Mapa tab of the brief is a priority-2 feature
/// and is not shown until it works (acceptance criterion 5). An
/// [IndexedStack] keeps each tab's scroll position and state; on any tab but
/// Início, the back button first returns to Início.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;
  final ValueNotifier<int> _exploreSection = ValueNotifier<int>(0);

  void _select(int index) => setState(() => _index = index);

  void _openExplore(int section) {
    // A ValueNotifier only notifies on change: reset it first so that asking
    // twice for the same section still reaches the Explorar tab bar.
    _exploreSection.value = -1;
    _exploreSection.value = section;
    _select(1);
  }

  @override
  void dispose() {
    _exploreSection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          _select(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: <Widget>[
            HomeScreen(onOpenExplore: _openExplore, onOpenPassport: () => _select(2)),
            ExploreScreen(sectionRequests: _exploreSection),
            const PassportScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: const <NavigationDestination>[
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Início'),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Explorar',
            ),
            NavigationDestination(
              icon: Icon(Icons.card_membership_outlined),
              selectedIcon: Icon(Icons.card_membership),
              label: 'Passaporte',
            ),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
          ],
        ),
      ),
    );
  }
}
