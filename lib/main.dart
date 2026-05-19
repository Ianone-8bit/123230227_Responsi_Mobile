import 'package:flutter/material.dart';
import 'services/hive_service.dart';
import 'services/shared_pref_service.dart';
import 'pages/login_page.dart';
import 'pages/main_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  final loggedIn = await SharedPrefService.isLoggedIn();
  runApp(HydraGamesApp(loggedIn: loggedIn));
}

class HydraGamesApp extends StatelessWidget {
  final bool loggedIn;
  const HydraGamesApp({super.key, required this.loggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hydra Games',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00BFFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF1E1E1E),
          selectedItemColor: Color(0xFF00BFFF),
          unselectedItemColor: Colors.grey,
        ),
      ),
      home: loggedIn ? const MainPage() : const LoginPage(),
    );
  }
}
