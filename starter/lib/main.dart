import 'package:flutter/material.dart';
import 'package:memory_cards/screens/home_screen.dart';
import 'utils/notification_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const MemoryCardsApp());
}

class MemoryCardsApp extends StatefulWidget {
  const MemoryCardsApp({super.key});

  @override
  State<MemoryCardsApp> createState() => _MemoryCardsAppState();
}

class _MemoryCardsAppState extends State<MemoryCardsApp> {
  // Logic to hold the current theme state
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memory Cards',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      // Pass the state and the function down
      home: HomeScreen(
        currentThemeMode: _themeMode,
        onThemeChanged: _toggleTheme,
      ),
    );
  }
}