import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../data/models/auth_model.dart';
import 'global_ai_trading/portfolio_dashboard_screen.dart';
import 'global_ai_trading/marketplace_screen.dart';
import 'global_ai_trading/messages_screen.dart';
import 'global_ai_trading/settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const PortfolioDashboardScreen(),
    const MarketplaceScreen(),
    const MessagesScreen(),
    const SettingsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final secondaryColor = theme.colorScheme.secondary;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Action for "QUÉT AI"
        },
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.qr_code_scanner, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.home_outlined, Icons.home, 'TRANG CHỦ', 0, primaryColor, secondaryColor),
            _buildNavItem(Icons.storefront_outlined, Icons.storefront, 'CHỢ', 1, primaryColor, secondaryColor),
            const SizedBox(width: 48), // Space for FAB
            _buildNavItem(Icons.message_outlined, Icons.message, 'TIN NHẮN', 2, primaryColor, secondaryColor),
            _buildNavItem(Icons.person_outline, Icons.person, 'TÀI KHOẢN', 3, primaryColor, secondaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData unselectedIcon, IconData selectedIcon, String label, int index, Color primary, Color secondary) {
    final isSelected = _selectedIndex == index;
    final color = isSelected ? primary : secondary.withOpacity(0.5);
    
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isSelected ? selectedIcon : unselectedIcon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
