import 'package:flutter/material.dart';

import 'distributor_dashboard_page.dart';
import 'storage/distributor_storage_page.dart';
import 'peternaks/peternaks_list_page.dart';
import 'calendar/distributor_calendar_page.dart';

class DistributorHomeShell extends StatefulWidget {
  const DistributorHomeShell({super.key});

  @override
  State<DistributorHomeShell> createState() => _DistributorHomeShellState();
}

class _DistributorHomeShellState extends State<DistributorHomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DistributorDashboardPage(),
      const DistributorStoragePage(),
      const PeternaksListPage(),
      const DistributorCalendarPage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black. withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          backgroundColor: Colors.transparent,
          indicatorColor: const Color(0xFFC8E6C9), // Light green
          height: 65,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, color: Color(0xFF9E9E9E)),
              selectedIcon: Icon(Icons.dashboard_rounded, color: Color(0xFF4CAF50)),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined, color: Color(0xFF9E9E9E)),
              selectedIcon: Icon(Icons.inventory_2_rounded, color: Color(0xFF4CAF50)),
              label: 'Storage',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline, color: Color(0xFF9E9E9E)),
              selectedIcon: Icon(Icons.people, color: Color(0xFF4CAF50)),
              label: 'Peternak',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined, color: Color(0xFF9E9E9E)),
              selectedIcon: Icon(Icons.calendar_today, color: Color(0xFF4CAF50)),
              label: 'Kalender',
            ),
          ],
        ),
      ),
    );
  }
}