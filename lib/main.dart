import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/router_service.dart';
import 'theme/app_theme.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RouterService()..connectToRouter()),
      ],
      child: const WifiRouterApp(),
    ),
  );
}

class WifiRouterApp extends StatefulWidget {
  const WifiRouterApp({super.key});

  @override
  State<WifiRouterApp> createState() => _WifiRouterAppState();
}

class _WifiRouterAppState extends State<WifiRouterApp> {
  bool _isDarkMode = true; // Minimalist Dark default

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wi-Fi Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: DashboardScreen(
        onToggleTheme: _toggleTheme,
        isDarkMode: _isDarkMode,
      ),
    );
  }
}
