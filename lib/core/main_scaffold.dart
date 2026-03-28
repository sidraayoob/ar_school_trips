import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'mock_data.dart';
import '../screens/packages_screen.dart';
import '../screens/qr_scanner_screen.dart';
import '../screens/acheivements.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  List<Widget> _buildScreens(bool isAdmin) => [
    const PackagesScreen(),
    const QRScannerScreen(),
    const AchievementsScreen(),
    const Placeholder(), // Profile placeholder
  ];

  List<BottomNavigationBarItem> _buildNavItems(bool isAdmin) => [
    const BottomNavigationBarItem(
      icon: Icon(Icons.explore_outlined),
      activeIcon: Icon(Icons.explore),
      label: 'Packages',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.qr_code_scanner_outlined),
      activeIcon: Icon(Icons.qr_code_scanner),
      label: 'Scan',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.emoji_events_outlined),
      activeIcon: Icon(Icons.emoji_events),
      label: 'Achievements',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.person_outline),
      activeIcon: Icon(Icons.person),
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final provider  = context.watch<AppProvider>();
    final isAdmin   = provider.isAdmin;
    final idx       = provider.currentNavIndex;
    final screens   = _buildScreens(isAdmin);
    final navItems  = _buildNavItems(isAdmin);
    final safeIdx   = idx.clamp(0, screens.length - 1);

    return Scaffold(
      body: IndexedStack(
        index: safeIdx,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: BottomNavigationBar(
          currentIndex: safeIdx,
          onTap: (i) => provider.setNavIndex(i),
          items: navItems,
        ),
      ),
    );
  }
}
