import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../presentation/notifiers/navigation_notifier.dart';
import '../../modules/characters/presentation/screens/characters_screen.dart';
import '../../modules/favorites/presentation/screens/favorites_screen.dart';

// Root shell with BottomNavigationBar.
// The selected tab index is stored in NavigationNotifier (no setState).
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    // Screens for each tab.
    final screens = <Widget>[
      const CharactersScreen(),
      const FavoritesScreen(),
    ];

    // Read current tab index from provider.
    final nav = context.watch<NavigationNotifier>();

    return Scaffold(
      body: screens[nav.index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: nav.index,
        // Update notifier when user taps a tab.
        onTap: context.read<NavigationNotifier>().setIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Characters',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
