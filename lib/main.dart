import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'constants/categories.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/expense_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Windows / Linux / macOS desktop par sqflite ke liye zaroori
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await getApplicationSupportDirectory();
    await databaseFactory.setDatabasesPath(dir.path);
  }

  await store.load(); // opens the database and loads this month's data
  await auth.restoreSession(); // keeps the user logged in between launches
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: kBackground,
        colorScheme: const ColorScheme.dark(
          primary: kPrimary,
          surface: kCard,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: kCard,
          foregroundColor: kText,
          elevation: 0,
        ),
      ),
      home: auth.isLoggedIn ? const HomeShell() : const LoginScreen(),
    );
  }
}