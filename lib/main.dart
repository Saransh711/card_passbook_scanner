// lib/main.dart

import 'package:flutter/material.dart';

import 'package:scanner/app.dart';
import 'package:scanner/core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const App());
}
