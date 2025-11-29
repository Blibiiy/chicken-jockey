import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'router.dart';
import 'features/auth/login_page.dart';
import 'features/farmer/farmer_home_shell.dart';
import 'features/farmer/daily_reports/daily_reports_list_page.dart';
import 'features/farmer/daily_reports/daily_reports_form_page.dart';
import 'features/farmer/requests/requests_list_page.dart';
import 'features/farmer/requests/request_form_page.dart';
import 'features/farmer/calendar/farm_calendar_page.dart';
import 'features/distributor/distributor_home_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Farm Coordination',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Warna hijau medium yang nyaman
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4CAF50), // Medium green
          primary: const Color(0xFF4CAF50),
          primaryContainer: const Color(0xFFC8E6C9),
          secondary: const Color(0xFF42A5F5), // Soft blue
          secondaryContainer: const Color(0xFFBBDEFB),
          tertiary: const Color(0xFFFF9800), // Soft orange
          tertiaryContainer: const Color(0xFFFFE0B2),
          surface: const Color(0xFFFAFAFA),
          surfaceVariant: const Color(0xFFF5F5F5),
          background: const Color(0xFFF8F9FA),
          error: const Color(0xFFEF5350),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // Very light gray
        useMaterial3: true,
        
        // App bar theme
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4CAF50),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        
        // Input decoration
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        
        // Card
        cardTheme: CardThemeData(
          elevation: 1,
          shadowColor: Colors.black.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
        ),
        
        // FAB
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF4CAF50),
          foregroundColor: Colors.white,
          elevation: 3,
        ),
        
        // Buttons
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            padding: const EdgeInsets. symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF42A5F5),
            foregroundColor: Colors.white,
            elevation: 2,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      initialRoute: AppRouter.login,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRouter.login:
            return MaterialPageRoute(builder: (_) => const LoginPage());
          case AppRouter.farmerHome:
            return MaterialPageRoute(builder: (_) => const FarmerHomeShell());
          case AppRouter.dailyReports:
            return MaterialPageRoute(builder: (_) => const DailyReportsListPage());
          case AppRouter.dailyReportForm:
            return MaterialPageRoute(
                builder: (_) => const DailyReportFormPage(), settings: settings);
          case AppRouter.requests:
            return MaterialPageRoute(builder: (_) => const RequestsListPage());
          case AppRouter.requestForm:
            return MaterialPageRoute(builder: (_) => const RequestFormPage());
          case AppRouter.calendar:
            return MaterialPageRoute(builder: (_) => const FarmCalendarPage());
          case AppRouter.distributorHome:
            return MaterialPageRoute(builder: (_) => const DistributorHomeShell());
          default:
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                body: Center(child: Text('Route ${settings.name} not found')),
              ),
            );
        }
      },
    );
  }
}