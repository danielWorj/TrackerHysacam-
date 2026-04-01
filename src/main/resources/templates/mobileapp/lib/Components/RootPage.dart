import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Screen/InfosScreen.dart';
import '../Screen/PassageScreen.dart';
import '../Screen/ProfilScreen.dart';
import '../Screen/SignalementScreen.dart';
import 'Color/AppColors.dart';


/// Page racine de l'application.
/// Gère la navigation par onglets via un [BottomNavigationBar].
/// Chaque onglet correspond à une page principale de l'app.
class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _currentIndex = 0;

  /// Liste des pages correspondant aux onglets de navigation.
  static const List<Widget> _pages = [
    SignalementScreen(),
    PassagesScreen(),
    InfosScreen(),
    ProfilScreen(),
  ];

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    // Colorise la barre de statut système pour matcher le header vert
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: AppColors.appBarBackground,
      statusBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _HysacamNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}

/// Barre de navigation personnalisée HYSACAM.
/// Utilise [BottomNavigationBar] stable avec style fixedColor.
class _HysacamNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _HysacamNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.navBarBackground,
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.navBarBackground,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: _NavIcon(icon: Icons.flag_outlined),
            activeIcon: _NavIcon(icon: Icons.flag, isActive: true),
            label: 'Signaler',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(icon: Icons.calendar_today_outlined),
            activeIcon: _NavIcon(icon: Icons.calendar_today, isActive: true),
            label: 'Passages',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(icon: Icons.info_outline),
            activeIcon: _NavIcon(icon: Icons.info, isActive: true),
            label: 'Infos',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(icon: Icons.person_outline),
            activeIcon: _NavIcon(icon: Icons.person, isActive: true),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

/// Icône de navigation stylisée avec fond coloré quand active.
class _NavIcon extends StatelessWidget {
  final IconData icon;
  final bool isActive;

  const _NavIcon({required this.icon, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 28,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primaryLight : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        size: 20,
        color: isActive ? AppColors.primary : AppColors.textSecondary,
      ),
    );
  }
}