import 'package:flutter/material.dart';

import '../../router.dart';
import '../../state/app_state.dart';
import 'farmer_dashboard_page.dart';
import 'daily_reports/daily_reports_list_page.dart';
import 'calendar/farm_calendar_page.dart';
import 'storage/storage_page.dart';

class FarmerHomeShell extends StatefulWidget {
  const FarmerHomeShell({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<FarmerHomeShell> createState() => _FarmerHomeShellState();
}

class _FarmerHomeShellState extends State<FarmerHomeShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  void goToTab(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      FarmerDashboardPage(onNavigateToTab: goToTab),
      const DailyReportsListPage(),
      const FarmCalendarPage(),
      const StoragePage(),
    ];

    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) => Scaffold(
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded),
              label: 'Laporan',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Kalender',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2_rounded),
              label: 'Storage',
            ),
          ],
        ),
      ),
    );
  }
}