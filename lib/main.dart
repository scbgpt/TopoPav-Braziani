import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const TopoPavApp());

class TopoPavApp extends StatelessWidget {
  const TopoPavApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF0B5E55), brightness: Brightness.light);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TopoPav Braziani',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFF4F7F6),
        inputDecorationTheme: const InputDecorationTheme(filled: true),
        cardTheme: const CardThemeData(elevation: 0.5, margin: EdgeInsets.symmetric(vertical: 4)),
      ),
      home: const HomeScreen(),
    );
  }
}
