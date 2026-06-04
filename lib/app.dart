import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/map/map_screen.dart';
import 'features/routes/routes_list_screen.dart';
import 'services/home_controller.dart';

class BusIngaApp extends StatelessWidget {
  const BusIngaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BusIngá',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeShell(),
    );
  }
}

/// Casca com NavigationBar: Mapa | Linhas.
///
/// A aba ativa vive no [HomeController], para que outras telas possam pedir
/// "ver no mapa" e a casca troque de aba automaticamente.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeController>();

    return Scaffold(
      body: IndexedStack(
        index: home.currentTab,
        children: const [
          MapScreen(),
          RoutesListScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: NavigationBar(
          selectedIndex: home.currentTab,
          onDestinationSelected: home.goToTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map_rounded),
              label: 'Mapa',
            ),
            NavigationDestination(
              icon: Icon(Icons.directions_bus_outlined),
              selectedIcon: Icon(Icons.directions_bus_rounded),
              label: 'Linhas',
            ),
          ],
        ),
      ),
    );
  }
}
