import 'package:flutter/material.dart';
import 'package:safeguard_mobile/features/women_safety/screens/women_safety_dashboard.dart';
import 'package:safeguard_mobile/features/child_safety/screens/child_dashboard.dart';
import 'package:safeguard_mobile/features/parent_safety/screens/parent_dashboard.dart';
import 'package:safeguard_mobile/features/navigation/screens/map_screen.dart';
import 'package:safeguard_mobile/features/navigation/screens/history_screen.dart';
import 'package:safeguard_mobile/features/navigation/screens/settings_screen.dart';

class RootNavigation extends StatefulWidget {
  final String role;
  const RootNavigation({super.key, required this.role});

  @override
  State<RootNavigation> createState() => _RootNavigationState();
}

class _RootNavigationState extends State<RootNavigation> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _getSelectedScreen(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          backgroundColor: const Color(0xFF0F172A),
          selectedItemColor: _getRoleColor(),
          unselectedItemColor: Colors.white24,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Map'),
            BottomNavigationBarItem(icon: Icon(Icons.history_rounded), label: 'History'),
            BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: 'Settings'),
          ],
        ),
      ),
    );
  }

  Widget _getSelectedScreen() {
    switch (_selectedIndex) {
      case 0: return _getDashboard();
      case 1: return const MapScreen();
      case 2: return const HistoryScreen();
      case 3: return const SettingsScreen();
      default: return _getDashboard();
    }
  }

  Widget _getDashboard() {
    switch (widget.role) {
      case 'Woman': return const WomanDashboard();
      case 'Child': return const ChildDashboard();
      case 'Parent': return const ParentDashboard();
      default: return const WomanDashboard();
    }
  }

  Color _getRoleColor() {
    switch (widget.role) {
      case 'Woman': return const Color(0xFFEC4899);
      case 'Child': return const Color(0xFF10B981);
      case 'Parent': return const Color(0xFF6366F1);
      default: return const Color(0xFF6366F1);
    }
  }
}
