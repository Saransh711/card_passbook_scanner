// lib/app.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/di/injection_container.dart';
import 'package:scanner/core/theme/app_theme.dart';
import 'package:scanner/features/card_scanner/presentation/pages/card_scanner_page.dart';
import 'package:scanner/features/home/presentation/bloc/scan_history_bloc.dart';
import 'package:scanner/features/home/presentation/pages/home_page.dart';
import 'package:scanner/features/passbook_scanner/presentation/pages/passbook_scanner_page.dart';

/// Root [MaterialApp]: themes, system theme mode, and named routes.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      initialRoute: '/',
      routes: <String, WidgetBuilder>{
        '/': (BuildContext context) => BlocProvider<ScanHistoryBloc>.value(
              value: sl<ScanHistoryBloc>(),
              child: const HomeScreen(),
            ),
        '/card': (BuildContext context) => const CardScannerPage(),
        '/passbook': (BuildContext context) => const PassbookScannerPage(),
      },
    );
  }
}
