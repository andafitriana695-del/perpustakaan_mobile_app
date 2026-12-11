import 'package:flutter/material.dart';

import '../config/theme.dart';
import 'beranda_screen.dart';
import 'katalog_screen.dart';
import 'menu_screen.dart';
import 'profil_screen.dart';
import 'riwayat_screen.dart';

/// Shell utama aplikasi — bottom navigation: Beranda, Katalog, Riwayat, Profil, Menu.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  static MainShellState? of(BuildContext context) {
    return context.findAncestorStateOfType<MainShellState>();
  }

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _index = 0;

  final _screens = const [
    BerandaScreen(),
    KatalogScreen(),
    RiwayatScreen(),
    ProfilScreen(),
    MenuScreen(),
  ];

  void goToTab(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: goToTab,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.infoBg,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AppColors.primary), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book, color: AppColors.primary), label: 'Katalog'),
          NavigationDestination(icon: Icon(Icons.access_time_outlined), selectedIcon: Icon(Icons.access_time_filled, color: AppColors.primary), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: AppColors.primary), label: 'Profil'),
          NavigationDestination(icon: Icon(Icons.menu), selectedIcon: Icon(Icons.menu, color: AppColors.primary), label: 'Menu'),
        ],
      ),
    );
  }
}
