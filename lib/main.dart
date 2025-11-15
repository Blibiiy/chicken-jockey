import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'theme.dart';
import 'router.dart';
import 'features/auth/login_page.dart';
import 'features/farmer/farmer_home_shell.dart';
import 'features/farmer/daily_reports/daily_reports_form_page.dart';
import 'features/farmer/requests/request_form_page.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  Intl.defaultLocale = 'id_ID';
  runApp(const FarmApp());
}

class FarmApp extends StatelessWidget {
  const FarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) => MaterialApp(
        title: 'Farm Coordination',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        initialRoute: AppRouter.login,
        routes: {
          AppRouter.login: (_) => const LoginPage(),
          AppRouter.farmerHome: (_) => const FarmerHomeShell(),
          // Form routes (dibuka dari dalam tab)
          AppRouter.dailyReportForm: (_) => const DailyReportFormPage(),
          AppRouter.requestForm: (_) => const RequestFormPage(),
        },
      ),
    );
  }
}