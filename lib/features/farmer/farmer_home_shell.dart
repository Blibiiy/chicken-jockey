import 'package:flutter/material.dart';

import 'farmer_dashboard_page.dart';
import 'daily_reports/daily_reports_list_page.dart';
import 'calendar/farm_calendar_page.dart';
import 'storage/storage_page.dart';

class FarmerHomeShell extends StatefulWidget {
  const FarmerHomeShell({super. key});

  @override
  State<FarmerHomeShell> createState() => _FarmerHomeShellState();
}

class _FarmerHomeShellState extends State<FarmerHomeShell> {
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      FarmerDashboardPage(onNavigateToTab: _onTabTapped),
      const DailyReportsListPage(),
      const FarmCalendarPage(),
      const StoragePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors. black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabTapped,
          backgroundColor: Colors.transparent,
          indicatorColor: const Color(0xFFC8E6C9), // Light green
          height: 65,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons. dashboard_outlined, color: Color(0xFF9E9E9E)),
              selectedIcon: Icon(Icons.dashboard_rounded, color: Color(0xFF4CAF50)),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined, color: Color(0xFF9E9E9E)),
              selectedIcon: Icon(Icons.assignment, color: Color(0xFF4CAF50)),
              label: 'Laporan',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined, color: Color(0xFF9E9E9E)),
              selectedIcon: Icon(Icons.calendar_today, color: Color(0xFF4CAF50)),
              label: 'Kalender',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined, color: Color(0xFF9E9E9E)),
              selectedIcon: Icon(Icons.inventory_2, color: Color(0xFF4CAF50)),
              label: 'Storage',
            ),
          ],
        ),
      ),
    );
  }
}